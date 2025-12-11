### Data Sources ###

data "cloudstack_zone" "dku" {
    filter {
        name  = "name"
        value = "DKU"
    }
}

data "cloudstack_service_offering" "medium" {
    filter {
        name  = "name"
        value = "Medium"
    }
}


### CloudStack Network Resource ###

resource "cloudstack_network" "isolated" {
    name             = "terraform-isolated-${var.student_id}"
    display_text     = "Terraform Isolated Network"
    cidr             = "192.168.0.0/24"
    network_offering = "DefaultIsolatedNetworkOfferingWithSourceNatService"
    zone             = data.cloudstack_zone.dku.name
}

resource "cloudstack_ipaddress" "nat" {
    network_id = cloudstack_network.isolated.id
}


### Network Firewall and Port Forward Rules ###

resource "time_sleep" "wait_for_ip_ready" {
    depends_on = [
        cloudstack_ipaddress.nat
    ]
    create_duration = "60s"
}

resource "cloudstack_firewall" "nat_rule" {
    ip_address_id = cloudstack_ipaddress.nat.id

    depends_on = [
        time_sleep.wait_for_ip_ready,
        cloudstack_instance.master,
        cloudstack_instance.worker
    ]

    rule {
        cidr_list = ["0.0.0.0/0"]
        protocol  = "tcp"
        ports     = ["8080", "22", "23", "80", "5000", "443"]
    }
}

resource "cloudstack_egress_firewall" "allow_outbound" {
    network_id = cloudstack_network.isolated.id

    depends_on = [ cloudstack_firewall.nat_rule ]

    rule {
        protocol  = "all"
        cidr_list = ["0.0.0.0/0"]
    }
}

resource "cloudstack_port_forward" "nat_forward_master" {
    ip_address_id   = cloudstack_ipaddress.nat.id

    depends_on = [ cloudstack_firewall.nat_rule ]

    forward {
        protocol           = "tcp"
        private_port       = 30880
        public_port        = 8080
        virtual_machine_id = cloudstack_instance.master.id
    }

    forward {
        protocol           = "tcp"
        private_port       = 30022
        public_port        = 22
        virtual_machine_id = cloudstack_instance.master.id
    }

    forward {
        protocol           = "tcp"
        private_port       = 22
        public_port        = 23
        virtual_machine_id = cloudstack_instance.master.id
    }

    forward {
        protocol           = "tcp"
        private_port       = 30080  
        public_port        = 80
        virtual_machine_id = cloudstack_instance.master.id
    }

    forward {
        protocol           = "tcp"
        private_port       = 30500
        public_port        = 5000
        virtual_machine_id = cloudstack_instance.master.id
    }

    forward {
        protocol           = "tcp"
        private_port       = 6443
        public_port        = 443
        virtual_machine_id = cloudstack_instance.master.id
    }
}


### Virtual Machine Resources ###

resource "cloudstack_instance" "master" {
    name               = "terraform-master-${var.student_id}"
    service_offering   = data.cloudstack_service_offering.medium.id
    network_id         = cloudstack_network.isolated.id
    template           = "5e526193-3f7d-4929-bf6b-bc3360f2a3d8"
    zone               = data.cloudstack_zone.dku.name
    root_disk_size     = var.root_disk_size
    expunge            = true
}

resource "cloudstack_instance" "worker" {
    count              = var.worker_instance_count
    name               = "terraform-worker-${var.student_id}-${count.index}"
    service_offering   = data.cloudstack_service_offering.medium.id
    network_id         = cloudstack_network.isolated.id
    template           = "5e526193-3f7d-4929-bf6b-bc3360f2a3d8"
    zone               = data.cloudstack_zone.dku.name
    root_disk_size     = var.root_disk_size
    expunge            = true
}


### Ansible Inventory ###

resource "local_file" "ansible_inventory" {
    filename    = "${path.module}/../ansible/inventory/hosts.ini"
    content     = templatefile("${path.module}/ansible_inventory.tpl", {
        master          = cloudstack_instance.master
        workers         = cloudstack_instance.worker[*]
        bastion_ip      = cloudstack_ipaddress.nat.ip_address
        bastion_port    = "23"
    })
}

resource "null_resource" "update_ansible_vars" {
    depends_on = [ time_sleep.wait_for_ip_ready ]

    triggers = {
        public_ip = cloudstack_ipaddress.nat.ip_address
    }

    provisioner "local-exec" {
        command = <<EOT
            sed -i '/k8s_public_ip:/d' ${path.module}/../ansible/roles/k8s_master/vars/main.yml
            echo "" >> ${path.module}/../ansible/roles/k8s_master/vars/main.yml
            echo "k8s_public_ip: ${cloudstack_ipaddress.nat.ip_address}" >> ${path.module}/../ansible/roles/k8s_master/vars/main.yml
        EOT
    }
}

resource "local_file" "ssh_key_add" {
    filename    = "${path.module}/../ansible/ssh_key_add.sh"
    file_permission = "0754"
    content     = templatefile("${path.module}/ssh_key_add.tpl", {
        master          = cloudstack_instance.master
        workers         = cloudstack_instance.worker[*]
        bastion_ip      = cloudstack_ipaddress.nat.ip_address
        bastion_port    = "23"
    })
}
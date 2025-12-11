output "isolated_network_id" {
    value = cloudstack_network.isolated.id
}

output "master_node_ips" {
    value = "${cloudstack_instance.master.name}: ${cloudstack_instance.master.ip_address}"
}

output "worker_node_ips" {
    value = [for instance in cloudstack_instance.worker : "${instance.name}: ${instance.ip_address}"]
}

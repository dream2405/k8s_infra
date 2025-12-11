[k8s_masters]
${master.name} ansible_host=${master.ip_address} 

[k8s_workers]
%{ for vm in workers ~}
${vm.name} ansible_host=${vm.ip_address}
%{ endfor ~}

[all:vars]
ansible_python_interpreter=/usr/bin/python3
ansible_ssh_private_key_file=~/.ssh/k8s_ansible
ansible_ssh_common_args='-o StrictHostKeyChecking=no -o ProxyJump=ubuntu@${bastion_ip}:${bastion_port}'
ansible_user=ubuntu

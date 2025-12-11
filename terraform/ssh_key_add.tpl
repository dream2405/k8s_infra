#!/bin/bash

set -e

rm -f ~/.ssh/k8s_ansible ~/.ssh/k8s_ansible.pub

ssh-keygen -f ~/.ssh/known_hosts -R "[${bastion_ip}]:${bastion_port}" || true

ssh-keygen -t ed25519 -f ~/.ssh/k8s_ansible -N "" -q -C "k8s_ansible_key_generated_by_terraform"

OPTION="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"

ssh-copy-id $OPTION -p ${bastion_port} -i ~/.ssh/k8s_ansible.pub ubuntu@${bastion_ip}

ssh-copy-id $OPTION -i ~/.ssh/k8s_ansible.pub -o "ProxyJump ubuntu@${bastion_ip}:${bastion_port}" ubuntu@${master.ip_address}

%{ for vm in workers ~}
ssh-copy-id $OPTION -i ~/.ssh/k8s_ansible.pub -o "ProxyJump ubuntu@${bastion_ip}:${bastion_port}" ubuntu@${vm.ip_address}
%{ endfor ~}
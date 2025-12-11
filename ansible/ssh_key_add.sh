#!/bin/bash

set -e

rm -f ~/.ssh/k8s_ansible ~/.ssh/k8s_ansible.pub

ssh-keygen -f ~/.ssh/known_hosts -R "[10.0.1.71]:23" || true

ssh-keygen -t ed25519 -f ~/.ssh/k8s_ansible -N "" -q -C "k8s_ansible_key_generated_by_terraform"

OPTION="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"

ssh-copy-id $OPTION -p 23 -i ~/.ssh/k8s_ansible.pub ubuntu@10.0.1.71

ssh-copy-id $OPTION -i ~/.ssh/k8s_ansible.pub -o "ProxyJump ubuntu@10.0.1.71:23" ubuntu@192.168.0.212

ssh-copy-id $OPTION -i ~/.ssh/k8s_ansible.pub -o "ProxyJump ubuntu@10.0.1.71:23" ubuntu@192.168.0.163
ssh-copy-id $OPTION -i ~/.ssh/k8s_ansible.pub -o "ProxyJump ubuntu@10.0.1.71:23" ubuntu@192.168.0.153

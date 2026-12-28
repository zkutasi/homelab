#!/bin/bash

# The state files hold the VM user's password: the files Terraform writes are readable by the owner only
umask 077
terraform destroy -target=proxmox_virtual_environment_vm.k8s_controller_vm
terraform destroy -target=proxmox_virtual_environment_vm.k8s_worker_vm

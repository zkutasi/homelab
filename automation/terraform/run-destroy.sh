#!/bin/bash

# The state files hold the VM user's password: the files Terraform writes are readable by the owner only
umask 077
terraform destroy

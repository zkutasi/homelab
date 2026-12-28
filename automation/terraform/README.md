# Terraform

Terraform enables you to safely and predictably create, change, and improve infrastructure. It is a source-available tool that codifies APIs into declarative configuration files that can be shared amongst team members, treated as code, edited, reviewed, and versioned.

- [Official site](https://developer.hashicorp.com/terraform)
- [Source repository](https://github.com/hashicorp/terraform)
- [Documentation](https://developer.hashicorp.com/terraform/docs)
- ~~Image repo~~
- ~~Other sites~~

In 2023 HashiCorp moved this tool from an open source license (MPL) to the Business Source License (BSL), so if you still want to use it in the future, probably a good way to go is to look into [OpenTofu](https://opentofu.org/). It still uses the same language to write the IaC, and is completely still open source.

- [Official site](https://opentofu.org/)
- [Source repository](https://github.com/opentofu/opentofu)
- [Documentation](https://opentofu.org/docs/)
- ~~Image repo~~
- ~~Other sites~~

## The setup

I run a 3-Node Proxmox cluster, where I have a Kubernetes cluster in 3+3 VMs. Handling the VM Provisioning was done using Terraform.

The creatable objects are in the `main.tf` file.

The `vars.tf` file holds the schema for the config you need to pass in (see later).

## Prerequisites

- A few VMs or Hosts for Nodes
- Proxmox is set up with the required roles and settings for Terraform

## Usage

### Deploy Terraform

1. Install Terraform on the control server with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook automation/terraform/deploy-terraform.yaml --no-check
    ```

### Provision the VMs

1. Create the configuration files: Create file `terraform.tfvars`, with the following required content

    |Variable|Description|
    |--------|-----------|
    |pves|A list of Proxmox Virtual Environments (PVE), with `name` and `address` (IP) fields|
    |endpoint|The PVE system's entry HTTP address|
    |api_token|The Terraform user's Proxmox API token, created beforehand|
    |ssh_password|The password of the Linux user `terraform` on the Proxmox hosts, the same value as `terraform.ssh_password` in the inventory|
    |k8s_controllers|A list of Kubernetes controller Hosts, with fields `address` (IP/mask), `cpu`, `disk`, `memory`, `name` (hostname), `node_name` (which PVE should have this VM) and `vm_id`|
    |k8s_workers|A list of Kubernetes worker hosts. Same fields are valid as for controllers. Additional fields: `disk_data`|
    |username|The username for the created VM Guest|
    |password|The password for the created user|

2. Run the terraform init command

    ```bash
    ./run-init.sh
    ```

3. Run terraform plan to see the execution plan, if it is syntactically correct even

    ```bash
    ./run-plan.sh
    ```

4. Run terraform apply to apply the plan

    ```bash
    ./run-apply.sh
    ```

## Metrics, Alerts, Notifications

## Commands

### Destroy things to start over

1. Run the full terraform destroy to remove everything, VMs, images, and config fragments included

    ```bash
    ./run-destroy.sh
    ```

2. Alternatively run the destroy VM only script to only delete the VMs and leave the images alone

    ```bash
    ./run-destroy-vm-only.sh
    ```

## Notable comments

- `terraform.tfstate` and its `.backup` hold the VM user's password in plaintext, like `terraform.tfvars`. They stay out of git, and are backed up with the `controlserver` host's `homelab` folder. The run scripts set `umask 077`, so Terraform writes them readable by the owner only

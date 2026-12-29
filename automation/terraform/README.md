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

I run a 3-Node Proxmox cluster, where I have a Kubernetes cluster in 3+3 VMs, and a standalone Proxmox host, `proxmox-nas`, with the control VM and the OpenMediaVault VM. Handling the VM Provisioning was done using Terraform.

Each set of VMs has a sub-folder, a Terraform project of its own, with its own files and state. The creatable objects are in its `main.tf` file, and its `variables.tf` file holds the schema for the config you need to pass in (see later):

- `k8s` - the Kubernetes cluster's VMs, one set
- `control` - the control VM, which Terraform and Ansible run on
- `omv` - the OpenMediaVault VM, with the host's hard disks passed through

Terraform runs through `common-terraform.sh` in the repository root, with the project folder given with `--project <folder>`, absolute or relative to the current folder. The commands below run from the repository root.

## Prerequisites

- The Proxmox hosts the VMs go on (`node_name` in the tfvars), with the storage of `vm_datastore` and the bridge of `bridge`
- For `k8s`: the `local` storage, which `image_datastore` names, has the `iso` and `snippets` content types enabled (in the PVE UI, Datacenter > Storage > local > Content, or `pvesm set local --content <its current types>,iso,snippets`). Terraform writes the snippets over SSH into `/var/lib/vz/snippets`, the only folder the `terraform` user may write into with sudo, so it has to be `local`
- Proxmox is set up with the required roles and settings for Terraform, by `configure-proxmox-terraform.yaml` (see the [Proxmox README](../../virtualization/proxmox/README.md))
- An API token of the `terraform@pve` user, created on one host of each Proxmox system (the cluster for `k8s`, `proxmox-nas` for `control` and `omv`); its secret shows only once

    ```bash
    pveum user token add terraform@pve terraform-token --privsep 0 --comment "Terraform"
    ```

  - `--privsep 0` lets the token use the user's ACLs: the user has no password, so the token is its only login

## Usage

### Ansible inventory setup

Terraform takes its configuration from each project's `terraform.tfvars`, not from the Ansible inventory. The only related inventory variable is `terraform.ssh_password`, listed in the [Proxmox README](../../virtualization/proxmox/README.md).

### Deploy the app

Steps 2 to 5 run for one project at a time; `<project>` is `k8s`, `control` or `omv`.

1. Install Terraform on the control server with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook automation/terraform/deploy-terraform.yaml --no-check
    ```

2. Decrypt the project's configuration file `<project>/terraform.tfvars` from its encrypted copy, or create it from scratch with the variables below. `common-terraform.sh` refuses to run while only the encrypted copy is there. After editing it, encrypt it again, so the committed copy stays current

    ```bash
    ./security/secret-mgmt/age-sops/sops.sh --decrypt automation/terraform/<project>/terraform.tfvars_encrypted
    ./security/secret-mgmt/age-sops/sops.sh --encrypt automation/terraform/<project>/terraform.tfvars
    ```

    `k8s`:

    |Name|Mandatory/Optional|Details|
    |----|------------------|-------|
    |pves|M|A list of Proxmox Virtual Environments (PVE), with `name` and `address` (IP) fields|
    |endpoint|M|The PVE system's entry HTTP address|
    |api_token|M|The Terraform user's Proxmox API token, as `terraform@pve!terraform-token=<secret>` (see Prerequisites)|
    |ssh_password|M|The password of the Linux user `terraform` on the Proxmox hosts, the same value as `terraform.ssh_password` in the inventory|
    |k8s_controllers|M|A list of Kubernetes controller Hosts, with fields `address` (IPv4 with its mask), `cpu` (cores), `disk` (the boot disk, GiB), `memory` (MiB), `name` (hostname), `node_name` (which PVE should have this VM, one of `pves`) and `vm_id` (at least 100). Names, VM ids and addresses are unique across the controllers and the workers. The names and addresses must match the Kubernetes nodes of the Ansible inventory and of KubeSpray's inventory|
    |k8s_workers|M|A list of Kubernetes worker hosts. Same fields are valid as for controllers. Additional fields: `disk_data` (the data disk, GiB). The names and addresses must match the Kubernetes nodes of the Ansible inventory and of KubeSpray's inventory|
    |username|M|The username for the created VM Guest|
    |password|M|The password for the created user, 32 letters and digits, e.g. from the generator in the root README's secrets section|
    |timezone|M|The VMs' timezone (e.g. `Europe/Budapest`)|
    |gateway|M|The VMs' default gateway|
    |dns_domain|M|The VMs' DNS search domain|
    |dns_servers|M|A list of the VMs' DNS servers|
    |image_datastore|M|The PVE storage, with the `iso` and `snippets` content types, for the Ubuntu cloud image and the cloud-init snippets: `local` (see Prerequisites)|
    |vm_datastore|M|The PVE storage the VMs' disks are created on|
    |bridge|M|The PVE network bridge the VMs are connected to (e.g. `vmbr0`)|

    `control` and `omv`:

    |Name|Mandatory/Optional|Details|
    |----|------------------|-------|
    |endpoint|M|The PVE system's entry HTTP address|
    |api_token|M|The Terraform user's Proxmox API token, as `terraform@pve!terraform-token=<secret>` (see Prerequisites)|
    |vm|M|The VM, with fields `name`, `node_name` (the PVE it runs on), `vm_id` (at least 100), `cpu` (cores), `memory` (MiB), `disk` (the boot disk, GiB) and `mac_address` (upper-case, as in `qm config <vm_id>`). For `omv` also `passthrough_disks`: the host's hard disks passed through whole, as device paths (e.g. `/dev/disk/by-label/hdd01`), which become `scsi1`, `scsi2`, ... in the list's order|
    |iso_datastore|M|The PVE storage, with the `iso` content type, holding the ISO the VM was installed from (e.g. `local`)|
    |vm_datastore|M|The PVE storage the VM's boot disk is on|
    |bridge|M|The PVE network bridge the VM is connected to (e.g. `vmbr0`)|

    Terraform checks the values before it plans (the `validation` blocks in `variables.tf`): a wrong unit, an unknown `node_name`, a duplicate or an address without its mask fails the plan with the variable's message.

3. Run the terraform init command

    ```bash
    ./common-terraform.sh --command init --project automation/terraform/<project>
    ```

4. Run terraform plan to see the execution plan, if it is syntactically correct even. The plan is saved as `tfplan` in the project folder

    ```bash
    ./common-terraform.sh --command plan --project automation/terraform/<project>
    ```

   For `control` and `omv`, the first plan imports the existing VM and its ISO (the `import` blocks), and updates in place only the settings that live in Terraform's state alone and that an import can't read: the VM's `reboot_after_update`, and the ISO's `overwrite`, `overwrite_unmanaged`, `upload_timeout` and `verify`. Any other change means `terraform.tfvars` differs from the VM's live config (`qm config <vm_id>`)

5. Run terraform apply to apply the saved plan: it does exactly what the plan showed, without asking again, then removes `tfplan`. Without a saved plan it refuses to run

    ```bash
    ./common-terraform.sh --command apply --project automation/terraform/<project>
    ```

## Metrics, Alerts, Notifications

## Commands

### Destroy things to start over

`control` and `omv` refuse to be destroyed or replaced (`prevent_destroy`, see Notable comments). For `k8s`, both destroy every Kubernetes node VM with its data disk, which holds Rook's Ceph OSDs, so every persistent volume of the cluster is lost.

1. Run the full terraform destroy to remove everything, VMs, images, and config fragments included

    ```bash
    ./common-terraform.sh --command destroy --project automation/terraform/k8s
    ```

2. Alternatively destroy only the VMs, and leave the images and config fragments alone

    ```bash
    ./common-terraform.sh --command destroy --vms-only --project automation/terraform/k8s
    ```

## Notable comments

### All projects

- Each project's `terraform.tfvars` holds its API token, and the `k8s` project's `terraform.tfstate`, its `.backup` and the saved plan `tfplan` hold the VM user's password in plaintext too. They stay out of git, and are backed up with the `controlserver` host's `homelab` folder. `common-terraform.sh` sets `umask 077`, so Terraform writes them readable by the owner only
- The provider versions are fixed in `main.tf`. After changing one, run the init with `-upgrade` (`./common-terraform.sh --command init --project automation/terraform/k8s -upgrade`)
- All options of `common-terraform.sh` other than its own are passed on to `terraform` (e.g. `./common-terraform.sh --command plan --project automation/terraform/k8s -compact-warnings`)

### k8s

- The cloud image is a dated Ubuntu release (`ubuntu_release` in `main.tf`) with its SHA-256 (`ubuntu_checksum`), which PVE checks on download. It keeps the file name `noble-server-cloudimg-amd64.img` the VMs were created from. Renovate bumps the release and the checksum together; a bump replaces the image on every PVE, but not the VMs (see below)
- The cloud image is downloaded once per PVE and not compared with the upstream file again (`overwrite = false`), so a new upstream build of the image doesn't replace the images, nor the VMs created from them
- The PVEs and the VMs are keyed by their `name`, not by their position in the lists of `terraform.tfvars`, so reordering a list changes nothing. Each VM takes the image and the user-data snippet of its own `node_name`, and gets a meta-data snippet of its own there (`meta-data-<name>.yaml`)
- The VMs ignore changes of their boot disk's image and of their cloud-init configuration: both are used only when a VM is created, so a change applies to new VMs only. To rebuild a VM with the current ones, plan its replacement explicitly, e.g. `./common-terraform.sh --command plan --project automation/terraform/k8s -replace='proxmox_virtual_environment_vm.k8s_worker_vm["k8s-worker-1"]'`, then apply
- The VM user logs in with its password and has passwordless sudo, as on the repository's other hosts. Cloud-init installs no SSH key: the control host's key is added to a new VM by hand (`ssh-copy-id`)
- The provider never reboots the VMs on its own (`reboot_after_update = false`), so an apply can't restart all Kubernetes nodes at once. A change that needs a restart stays pending in Proxmox (`qm pending <id>`) until each node is drained and restarted, one at a time; a change that needs the VM offline fails the apply instead
- On each PVE, the controller VM starts first and the worker 60 seconds later (`startup`), so etcd and the API server are up before the worker's kubelet; on a host shutdown, Proxmox stops them in reverse order
- The VMs' memory doesn't balloon (`floating` equals `dedicated`): the kubelet plans pods and evictions against a fixed node capacity, and a balloon taking memory back under host pressure would evict pods or OOM-kill them inside the guest. A host short of memory gets smaller VMs instead

### control and omv

- The VMs were installed by hand from the ISO in their CD-ROM drive, without cloud-init, and are brought into the state with that ISO by the `import` blocks in `main.tf`. The blocks stay: once the objects are in the state they do nothing, and with a lost state the next plan imports them again instead of creating new ones
- The ISO is the release the VM was installed from (`iso_release` in `main.tf`, with its SHA-256 in `iso_checksum`), downloaded from upstream only when it is missing from the storage (`overwrite = false`). It has no Renovate annotation: a newer installer would change nothing in the installed VM, only replace the file in its CD-ROM drive
- Proxmox doesn't keep the URL and the checksum a file was downloaded with, so an imported ISO would be replaced to set them: both are used only for the download and ignored afterwards (`ignore_changes`). A new release still replaces the ISO, as its `file_name` changes with it
- Neither VM may be destroyed or replaced (`prevent_destroy`): the control VM runs Terraform itself, and the OpenMediaVault VM's passed-through disks hold the NAS's data. A plan that would do either fails; remove the line from `main.tf` first if it is really meant
- The provider never reboots the VMs on its own (`reboot_after_update = false`): a change that needs a restart stays pending in Proxmox (`qm pending <vm_id>`) until the VM is restarted by hand. On the control VM that restart also stops the Terraform run, so it is never done from an apply
- The passed-through disks can only be changed by `root@pam`: Proxmox lets no other user, so neither the `terraform` user, set a raw device path on a VM. Adding, removing or reordering one in `passthrough_disks` fails the apply; change the VM by hand as root (`qm set <vm_id> --scsi<N> <path>`), then update `passthrough_disks` until the plan shows no change
- Neither VM has a startup order: both start when `proxmox-nas` boots (`on_boot`), in no set order

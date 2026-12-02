# LVM-exporter

The `lvm-prom-collector` textfile collector script of prometheus-community, for the LVM thin pools' metadata usage, which pve-exporter doesn't report.

- ~~Official site~~
- [Source repository](https://github.com/prometheus-community/node-exporter-textfile-collector-scripts)
- ~~Documentation~~
- ~~Image repo~~
- ~~Other sites~~

## The setup

A cron job runs the script as root every 5 minutes on the `proxmox` hosts and writes `lvm.prom` into node-exporter's textfile directory, so the metrics arrive with node-exporter's own.

## Prerequisites

1. Node-exporter with its textfile directory on the hosts (`node-exporter/host`)

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables into the `all` group_vars file:

    |Name|Mandatory/Optional|Details|
    |----|------------------|-------|

2. For each Ansible host, the following variables can be set

    |Name|Mandatory/Optional|Details|
    |----|------------------|-------|
    |node_exporter_textfiles_dir|M|The directory where node-exporter reads the textfiles from|

### Deploy the app

1. Install the script and its cron job with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/metrics/prometheus-exporters/lvm-exporter/deploy-lvm-exporter.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. Deploy the alert rules

    ```bash
    ./deploy-k8s.sh
    ```

    - `LVMThinPoolMetadataFilling`: a thin pool's metadata is more than 85% (warning) or 95% (critical) full; a pool whose metadata is full stops writing
    - The thin pools' data usage is alerted on by pve-exporter's `PVEStorageFilling`

## Commands

## Notable comments

- The script has no releases, so it is pinned to a git commit of the repository, which Renovate updates; the repository holds many scripts, so most updates don't change this one.
- The script runs only with `-t` (thin pools): its metrics are labelled with the volume group (`vgroup`) and the pool's UUID, but not the pool's name, which is fine while every volume group has one thin pool.
- The output goes to a temporary file that is renamed when complete, so node-exporter never reads a half-written file.

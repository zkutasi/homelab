# pve-exporter

Exposes information gathered from Proxmox VE cluster for use by the Prometheus monitoring system

- ~~Official site~~
- [Source repository](https://github.com/prometheus-pve/prometheus-pve-exporter)
- ~~Documentation~~
- [Image repo](https://hub.docker.com/r/prompve/prometheus-pve-exporter)
- ~~Other sites~~

## The setup

## Prerequisites

1. Generate a Proxmox VE user with specific readonly roles

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/metrics/prometheus-exporters/pve-exporter/configure-pve-exporter-role.yaml --no-check
    ```

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |pve_exporter.password|all|M|The password of the exporter's Proxmox VE user `pve-exporter@pve`, 16 letters and digits, e.g. from the generator in the root README's secrets section. `configure-pve-exporter-role.yaml` sets it in Proxmox VE, also on a user that exists already|
    |pve_exporter.port|all|M|The host port of the Proxmox VE exporter metrics endpoint|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/metrics/prometheus-exporters/pve-exporter/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/metrics/prometheus-exporters/pve-exporter/deploy-pve-exporter.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. Deploy the Prometheus configs locally

    ```bash
    ./deploy-k8s.sh
    ```

2. Load in any of the matching Grafana dashboards

## Commands

## Notable comments

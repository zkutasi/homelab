# Windows-exporter

Prometheus exporter for Windows machines

- ~~Official site~~
- [Source repository](https://github.com/prometheus-community/windows_exporter)
- ~~Documentation~~
- [Image repo](https://hub.docker.com/r/prometheuscommunity/windows-exporter)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |windows_exporter.port|all|M|The port of the Windows exporter metrics endpoint on the Windows hosts|

### Deploy the app

Deploy it manually.

### Post deployment

## Metrics, Alerts, Notifications

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/metrics/prometheus-exporters/windows-exporter/generate-configuration.yaml --no-check
    ```

2. Deploy the Prometheus configs locally

    ```bash
    ./deploy-k8s.sh
    ```

    - `WindowsDiskAlmostFull`: a drive letter's volume has less than 5% (warning) or 3% (critical) free space; volumes without a drive letter, like the recovery partition, are left out

## Commands

## Notable comments

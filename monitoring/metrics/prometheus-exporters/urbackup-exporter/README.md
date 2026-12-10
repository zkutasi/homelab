# Urbackup-exporter

Prometheus exporter for the UrBackup backup system

- ~~Official site~~
- [Source repository](https://github.com/ngosang/urbackup-exporter)
- ~~Documentation~~
- [Image repo](https://hub.docker.com/r/ngosang/urbackup-exporter)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |urbackup.username|all|M|A UrBackup Server web UI username|
    |urbackup.password|all|M|The password of that UrBackup Server user|
    |urbackup_exporter.port|all|M|The host port of the UrBackup exporter metrics endpoint|
    |urbackup.port_server_http|all|M|The host port of the UrBackup server web UI and API|
    |backup.backupserver_hostname|host|M|The hostname or IP address of the backupserver from the point of client. This can be different if the backupserver is on your LAN or external, from the point of the corresponding client|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/metrics/prometheus-exporters/urbackup-exporter/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/metrics/prometheus-exporters/urbackup-exporter/deploy-urbackup-exporter.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. Deploy the Prometheus configs locally

    ```bash
    ./deploy-k8s.sh
    ```

2. Load in any of the matching Grafana dashboards

    - [Official](https://github.com/ngosang/urbackup-exporter/blob/master/grafana/grafana_dashboard.json)

## Commands

## Notable comments

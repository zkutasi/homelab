# Kopia-exporter

A Prometheus exporter for Kopia backup repositories.

- ~~Official site~~
- [Source repository](https://github.com/ymettier/kopia_go_exporter)
- ~~Documentation~~
- [Image repo](https://github.com/ymettier/kopia_go_exporter/pkgs/container/kopia_go_exporter)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |kopia.client_password|all|M|The password on the client side|
    |kopia.port|all|M|The Kopia Server port any Server will listen on|
    |kopia_exporter.port|all|M|The host port of the Kopia exporter metrics endpoint|
    |backup.backupserver_hostname|host|M|The hostname or IP address of the backupserver from the point of client. This can be different if the backupserver is on your LAN or external, from the point of the corresponding client|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/metrics/prometheus-exporters/kopia-exporter/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/metrics/prometheus-exporters/kopia-exporter/deploy-kopia-exporter.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. Deploy the Prometheus configs locally

    ```bash
    ./deploy-k8s.sh
    ```

## Commands

## Notable comments

- No healthcheck: the image is distroless, with only the exporter binary and no shell or HTTP client, and the binary has no health command. Prometheus scraping it shows whether it's up.

# Smartctl-exporter

Export smartctl statistics to prometheus

- ~~Official site~~
- [Source repository](https://github.com/prometheus-community/smartctl_exporter)
- ~~Documentation~~
- [Image repo](https://hub.docker.com/r/prometheuscommunity/smartctl-exporter)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |port_smartctl_exporter|all|M|The host port of the smartctl exporter metrics endpoint|

### Deploy on the Kubernetes cluster

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/metrics/prometheus-exporters/smartctl-exporter/k8s/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Deploy on the Docker hosts

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/metrics/prometheus-exporters/smartctl-exporter/docker/deploy-smartctl-exporter.yaml --no-check
    ```

### Deploy on the Dockerless hosts

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/metrics/prometheus-exporters/smartctl-exporter/host/deploy-smartctl-exporter.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. Deploy the Prometheus configs locally

    ```bash
    ./deploy-k8s.sh
    ```

## Commands

## Notable comments

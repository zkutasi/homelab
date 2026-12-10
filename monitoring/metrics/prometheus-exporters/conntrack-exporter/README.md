# conntrack-exporter

Prometheus exporter for tracking network connections

- ~~Official site~~
- [Source repository](https://github.com/hiveco/conntrack_exporter)
- [Documentation](https://hub.docker.com/r/hiveco/conntrack_exporter)
- ~~Image repo~~
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |conntrack_exporter.port|all|M|The host port of the conntrack exporter metrics endpoint|

### Deploy on the hosts

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/metrics/prometheus-exporters/conntrack-exporter/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/metrics/prometheus-exporters/conntrack-exporter/deploy-conntrack-exporter.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. Deploy the Prometheus configs locally

    ```bash
    ./deploy-k8s.sh
    ```

## Commands

## Notable comments

- The exporter labels its series with the remote endpoint (`host:port`), which becomes `exported_host` next to the scrape's own `host`.
- It makes one series per remote endpoint and state, so a host with many peers makes many series; upstream recommends it for internal servers only.

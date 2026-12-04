# Texporter

A lightweight, high-performance eBPF-based network traffic exporter for Prometheus.

- ~~Official site~~
- [Source repository](https://github.com/kasd/texporter)
- ~~Documentation~~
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
    |port_texporter|all|M|The port of the texporter metrics endpoint|
    |texporter_interface|host|O|The interface to listen on. If not defined, that host will not have texporter installed.|

### Deploy on the hosts

1. Configure from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/network/texporter/host/configure-texporter.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/network/texporter/host/deploy-texporter.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/network/texporter/k8s/generate-configuration.yaml --no-check
    ```

2. Deploy the Prometheus configs locally

    ```bash
    ./deploy-k8s.sh
    ```

3. Load in any of the matching Grafana dashboards

    - [22901](https://grafana.com/grafana/dashboards/22901-traffic-monitoring/)

## Commands

## Notable comments

- A tad bit limited: for a given byte, it stores the source and destination IP. There is a possibility to enrich the IPs via reverse DNS lookup also
- The reverse DNS lookup was abysmally slow, even the metrics endpoint was not responding for long seconds.
- The binary has no version flag and carries no version, so every deploy run downloads it again and restarts the service. That's accepted until upstream adds a version flag.

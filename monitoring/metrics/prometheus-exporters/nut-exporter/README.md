# NUT Exporter

Network UPS Tools Prometheus Exporter

- ~~Official site~~
- [Source repository](https://github.com/DRuggeri/nut_exporter)
- ~~Documentation~~
- [Image repo](https://hub.docker.com/r/druggeri/nut_exporter)
- ~~Other sites~~

## The setup

## Prerequisites

- A NUT Server is up and running

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |port_nut_exporter|all|M|The host port of the NUT exporter metrics endpoint|
    |nut_server_monitoring_username|host|M|The username of the NUT monitoring user (monuser)|
    |nut_server_monitoring_password|host|M|The password of the NUT monitoring user|
    |ups|host|O|If the host has a UPS attached, create this mapping. Its `desc` labels the UPS metrics (default UPS)|
    |ups.name||M|The name of the UPS to identify|
    |ups.driver||M|The USB driver to use. Use nut-scanner to discover the value required.|
    |ups.vendorid||M|The UPS Vendor ID. Use nut-scanner to discover the value required.|
    |ups.productid||M|The UPS Product ID. Use nut-scanner to discover the value required.|
    |ups.desc||M|The UPS description|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/metrics/prometheus-exporters/nut-exporter/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/metrics/prometheus-exporters/nut-exporter/deploy-nut-exporter.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. Deploy the Prometheus configs locally

    ```bash
    ./deploy-k8s.sh
    ```

2. Load in any of the matching Grafana dashboards

    - [19308](https://grafana.com/grafana/dashboards/19308-prometheus-nut-exporter-for-druggeri/)

## Commands

## Notable comments

- I have chosen `network_mode=host`, because otherwise I would need to give a very specific IP address to the Synology NUT Server as allowed remote hosts.
- `nut-exporter` has no healthcheck in its compose file, as its image defines one

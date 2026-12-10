# Pihole-exporter

A Prometheus exporter for PI-Hole's Raspberry PI ad blocker

- ~~Official site~~
- [Source repository](https://github.com/eko/pihole-exporter)
- ~~Documentation~~
- [Image repo](https://hub.docker.com/r/ekofr/pihole-exporter)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |pihole.apikey|all|M|The API key (app password) of the Primary Pi-hole instance, generated on its web UI|
    |pihole.secondary_apikey|all|O|The API key (app password) of the Secondary Pi-hole instance, if there is one|
    |pihole_exporter.port|all|M|The host port of the Pi-hole exporter metrics endpoint|
    |pihole.port_webui_https|all|M|The host port of the Pi-hole web UI over HTTPS|
    |pihole.hostname|host|M|The hostname of the Primary Pi-hole instance|
    |pihole.secondary_hostname|host|O|The hostname of the Secondary Pi-hole instance|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/metrics/prometheus-exporters/pihole-exporter/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/metrics/prometheus-exporters/pihole-exporter/deploy-pihole-exporter.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. Deploy the Prometheus configs locally

    ```bash
    ./deploy-k8s.sh
    ```

    - `PiholeBlockingDisabled`: blocking has been disabled on a Pi-hole for 15 minutes
    - `PiholeBlocklistEmpty`: a Pi-hole's blocklist holds no domains, usually after a failed gravity update

2. Load in any of the matching Grafana dashboards

    - [10176](https://grafana.com/grafana/dashboards/10176-pi-hole-exporter/)

## Commands

## Notable comments

- No healthcheck: the image is distroless, with only the exporter binary and no shell or HTTP client, and the binary has no health command. Prometheus scraping it shows whether it's up.

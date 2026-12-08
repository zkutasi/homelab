# Speedtest-tracker

Speedtest Tracker is a self-hosted application that monitors the performance and uptime of your internet connection.

- [Official site](https://docs.speedtest-tracker.dev/)
- [Source repository](https://github.com/alexjustesen/speedtest-tracker)
- [Documentation](https://docs.speedtest-tracker.dev/)
- [Image repo](https://hub.docker.com/r/linuxserver/speedtest-tracker)
- ~~Other sites~~

## The setup

Deployed onto the Network appliance Host and measures every X minutes the speed and latency of the connection.

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |speedtest_tracker_api_key|all|O|An API token generated on the Speedtest Tracker UI|
    |speedtest_tracker_schedule|all|M|A cron-expression to specify how many times a test should be scheduled|
    |speedtest_tracker_app_key|all|M|A Laravel App-key, `base64:` and 32 random bytes in base64, from `echo "base64:$(openssl rand -base64 32)"`|
    |speedtest_tracker_app_url|all|M|The App URL used in notifications and emails|
    |port_speedtest_tracker_http|all|M|The host port of the Speedtest Tracker web UI over HTTP, also serving its metrics|
    |port_speedtest_tracker_https|all|M|The host port of the Speedtest Tracker web UI over HTTPS|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/network/testers/speedtest/speedtest-tracker/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/network/testers/speedtest/speedtest-tracker/deploy-speedtest-tracker.yaml --no-check
    ```

### Post deployment

1. For Homepage's widget, create an API token on the UI under `Settings -> API Tokens`, and add it to the inventory as `speedtest_tracker_api_key`

## Metrics, Alerts, Notifications

1. On the GUI, enable the Prometheus endpoint under `Settings -> Data Integrations`

2. Deploy the Prometheus configs locally

    ```bash
    ./deploy-k8s.sh
    ```

3. Load in any of the matching Grafana dashboards

    - [24608](https://grafana.com/grafana/dashboards/24608-speedtest-tracker/)

## Commands

## Notable comments

- The Prometheus endpoint and the API token stay manual steps: both live only in Speedtest Tracker's database, and neither has an environment variable, an API or a command-line command to set it.

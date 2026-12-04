# NetAlertX

Centralized network visibility and continuous asset discovery. Monitor devices, detect change, and stay aware across distributed networks.

- [Official site](https://netalertx.com/)
- [Source repository](https://github.com/netalertx/NetAlertX)
- ~~Documentation~~
- [Image repo](https://hub.docker.com/r/jokobsk/netalertx)
- ~~Other sites~~

## The setup

It runs on the `networkmonitoring` hosts and finds devices by ARP scanning the subnet.

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |netalertx_api_token|all|M|API token for interacting with the service from other Apps|
    |netalertx_interface|all|M|The interface to scan for devices from.|
    |port_netalertx|all|M|The host port of the NetAlertX web UI|
    |port_netalertx_graphql|all|M|The host port of the NetAlertX GraphQL API, also serving its metrics|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/network/discovery/netalertx/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/network/discovery/netalertx/deploy-netalertx.yaml --no-check
    ```

### Post deployment

1. Go to the UI, and in `Settings -> Core`, note your API token, and place it into `netalertx_api_token`.
2. Go to the UI and mark all known Devices as "not New"

## Metrics, Alerts, Notifications

1. Deploy the Prometheus configs locally

    ```bash
    ./deploy-k8s.sh
    ```

2. Load in any of the matching Grafana dashboards

    - [Official](https://docs.netalertx.com/samples/API/Grafana_Dashboard.json)

## Commands

## Notable comments

- `netalertx` has no healthcheck in its compose file, as its image defines one

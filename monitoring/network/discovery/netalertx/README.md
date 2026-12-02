# NetAlertX

Centralized network visibility and continuous asset discovery. Monitor devices, detect change, and stay aware across distributed networks.

- [Official site](https://netalertx.com/)
- [Source repository](https://github.com/netalertx/NetAlertX)
- ~~Documentation~~
- [Image repo](https://hub.docker.com/r/jokobsk/netalertx)
- ~~Other sites~~

## The setup

It runs on the first host of the `dnsserver` group and finds devices by ARP scanning the subnet.

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables into the `all` group_vars file:

    |Name|Mandatory/Optional|Details|
    |----|------------------|-------|
    |netalertx_api_token|M|API token for interacting with the service from other Apps|
    |netalertx_interface|M|The interface to scan for devices from.|
    |netalertx_subnet|M|The subnet to scan for devices.|
    |port_netalertx|M|The host port of the NetAlertX web UI|
    |port_netalertx_graphql|M|The host port of the NetAlertX GraphQL API, also serving its metrics|

2. For each Ansible host, the following variables can be set

    |Name|Mandatory/Optional|Details|
    |----|------------------|-------|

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

- No Pi-hole plugin is loaded: Pi-hole runs in Docker's bridge network and only sees pseudo-MACs (`ip-…`) for its clients, which NetAlertX's Pi-hole plugins skip.

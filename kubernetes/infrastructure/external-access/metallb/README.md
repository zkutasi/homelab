# MetalLB

A network load-balancer implementation for Kubernetes using standard routing protocols

- [Official site](https://metallb.io/)
- [Source repository](https://github.com/metallb/metallb)
- [Documentation](https://metallb.io/)
- [Helm Chart](https://github.com/metallb/metallb/tree/main/charts/metallb)
- ~~Image repo~~
- ~~Other sites~~

## The setup

The external access of the services inside the cluster will be provided on the IP level via MetalLB.

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook kubernetes/infrastructure/external-access/metallb/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. Some PrometheusAlerts are delivered by the chart itself

2. Load in any of the matching Grafana dashboards

    - [25519](https://grafana.com/grafana/dashboards/25519-metallb-l2-mode/)
    - [20162](https://grafana.com/grafana/dashboards/20162-metallb/)

## Commands

## Notable comments

# K8s-ephemeral-storage-metrics

Prometheus ephemeral storage metrics exporter

- ~~Official site~~
- [Source repository](https://github.com/jmcgrath207/k8s-ephemeral-storage-metrics)
- [Documentation](https://jmcgrath207.github.io/k8s-ephemeral-storage-metrics/)
- [Helm Chart](https://jmcgrath207.github.io/k8s-ephemeral-storage-metrics/chart)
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

### Deploy the app

1. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. Load in any of the matching Grafana dashboards

    - [22302](https://grafana.com/grafana/dashboards/22302-kubernetes-ephemeral-storage/)

## Commands

## Notable comments

- This is until kubelet supports it via [this issue](https://github.com/kubernetes/kubernetes/issues/69507)

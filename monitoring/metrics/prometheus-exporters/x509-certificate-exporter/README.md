# X509-certificate-exporter

A Prometheus exporter for X.509 certificates, built for Kubernetes first but equally happy as a standalone binary

- ~~Official site~~
- [Source repository](https://github.com/enix/x509-certificate-exporter)
- ~~Documentation~~
- [Helm Chart](https://github.com/enix/x509-certificate-exporter/tree/main/chart)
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

1. The [matching Grafana dashboard](https://github.com/enix/x509-certificate-exporter/blob/main/chart/grafana-dashboards/x509-certificate-exporter.json) will be auto-provisioned. If not, here it is: [13922](https://grafana.com/grafana/dashboards/13922-certificates-expiration-x509-certificate-exporter/)

## Commands

## Notable comments

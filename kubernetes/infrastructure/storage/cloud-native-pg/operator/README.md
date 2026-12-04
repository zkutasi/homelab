# CloudNativePG (CNPG)

The open-source platform designed to seamlessly manage the entire operational lifecycle of PostgreSQL databases within Kubernetes

- [Official site](https://cloudnative-pg.io)
- [Source repository](https://github.com/cloudnative-pg/)
- [Documentation](https://cloudnative-pg.io/docs)
- Helm Chart:
  - [Operator](https://github.com/cloudnative-pg/charts/tree/main/charts/cloudnative-pg)
  - [Cluster](https://github.com/cloudnative-pg/charts/tree/main/charts/cluster)
- ~~Image repo~~
- ~~Other sites~~

## The setup

A lot of services require some form of Database, 80% of them are fine with PostgreSQL. the 10% of the time a MariaDB is required, there is a wrapper for CNPG for that. The rest requires maybe its own flavor.

This is only the CNPG operator. For each service, that requires a Database, a separate Postgres instance will be created in those sections.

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

1. The [matching Grafana dashboard](https://github.com/cloudnative-pg/grafana-dashboards/blob/main/charts/cluster/grafana-dashboard.json) will be auto-provisioned.

## Commands

## Notable comments

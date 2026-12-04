# <APP_NAME>

A short introduction of the app

- ~~Official site~~
- ~~Source repository~~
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

### Deploy the app

### Post deployment

## Metrics, Alerts, Notifications

1. Deploy the Prometheus configs locally

    ```bash
    ./deploy-k8s.sh
    ```

2. Load in any of the matching Grafana dashboards

## Commands

## Notable comments

# Silence-operator

silence-operator manages Alertmanager silences via custom resources

- ~~Official site~~
- [Source repository](https://github.com/giantswarm/silence-operator)
- ~~Documentation~~
- [Helm Chart](https://github.com/giantswarm/silence-operator/tree/main/helm/silence-operator)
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

## Commands

## Notable comments

- Unfortunately Grafana's built in `Alert List` is not supporting Alertmanager, and there is no way to filter out Silenced alerts. So this operator only works if one uses AlertManager's UI or creates a custom one in Grafana with querying AlertManager.

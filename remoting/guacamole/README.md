# Guacamole

The Apache Guacamole proxy daemon (guacd), C API (libguac), and protocol support.

- [Official site](https://guacamole.apache.org/)
- [Source repository](https://github.com/apache/guacamole-server)
- [Documentation](https://guacamole.apache.org/doc/gug/)
- [Image repo](https://hub.docker.com/r/guacamole/guacd)
- ~~Other sites~~

## The setup

Deployed into the Kubernetes cluster.

## Prerequisites

- Cloud Native PG Operator installed

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook remoting/guacamole/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

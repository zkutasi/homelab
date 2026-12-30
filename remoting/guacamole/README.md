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
    |guacamole.admin_password|all|M|The password of Guacamole's `guacadmin` account, which `configure-guacamole.yaml` sets in place of the default `guacadmin` on a fresh install, 16 letters and digits, e.g. from the generator in the root README's secrets section|
    |guacamole.database_password|all|M|The Postgres database password, 12 letters and digits, e.g. from the generator in the root README's secrets section|
    |guacamole.url|all|M|The URL the app is reached on, without a trailing slash; the API `configure-guacamole.yaml` calls|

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

1. Replace the default `guacadmin/guacadmin` login's password with the inventory's. It is skipped once the default login no longer works

    ```bash
    ./common-ansible-run-playbook.sh --playbook remoting/guacamole/configure-guacamole.yaml --no-check
    ```

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- The chart's database init job loads Guacamole's own schema on the first start, which creates a `guacadmin/guacadmin` admin account. `configure-guacamole.yaml` changes its password only while that default login still works, so a password changed later in the inventory doesn't reach Guacamole.

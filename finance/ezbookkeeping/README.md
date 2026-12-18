# EZBookkeeping

ezBookkeeping is an open source, powerful, self-hosted personal finance app that is easy to use.

- [Official site](https://ezbookkeeping.mayswind.net/)
- [Source repository](https://github.com/mayswind/ezbookkeeping)
- [Documentation](https://ezbookkeeping.mayswind.net/installation/)
- [Image repo](https://hub.docker.com/r/mayswind/ezbookkeeping)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |ezbookkeeping.database_password|all|M|The Postgres database password, 12 letters and digits, e.g. from the generator in the root README's secrets section|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook finance/ezbookkeeping/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

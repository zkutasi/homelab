# Linkding

Self-hosted bookmark manager that is designed be to be minimal, fast, and easy to set up using Docker.

- [Official site](https://linkding.link/)
- [Source repository](https://github.com/sissbruecker/linkding)
- [Documentation](https://linkding.link/installation/)
- [Image repo](https://hub.docker.com/r/sissbruecker/linkding)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |linkding_superuser_name|all|M|The username of the first linkding superuser, created on the first start|
    |linkding_superuser_password|all|M|The password of that superuser|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook bookmarks/linkding/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- linkding creates its first superuser on start from `LD_SUPERUSER_NAME` and `LD_SUPERUSER_PASSWORD`, which the chart presets to a public default (`superuser`/`somesecret`); the inventory's `linkding_superuser_name` and `linkding_superuser_password` override them. A user that already exists is left alone, so a changed password in the inventory doesn't reach it.

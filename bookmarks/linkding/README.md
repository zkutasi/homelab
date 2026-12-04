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

1. Create a superuser account

    ```bash
    kubectl -n linkding exec -ti deployment/linkding -- python manage.py createsuperuser --username=XXX --email=XXX
    ```

## Metrics, Alerts, Notifications

## Commands

## Notable comments

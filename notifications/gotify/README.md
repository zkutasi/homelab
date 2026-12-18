# Gotify

A simple server for sending and receiving messages in real-time per WebSocket. (Includes a sleek web-ui)

- [Official site](https://gotify.net/)
- [Source repository](https://github.com/gotify/server)
- [Documentation](https://gotify.net/docs/)
- [Image repo](https://hub.docker.com/r/gotify/server)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |gotify.default_user_pass|all|M|The password of the default admin user|
    |gotify.url|all|M|The URL the app is reached on, without a trailing slash|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook notifications/gotify/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- Apprise's configuration generator creates or reuses a Gotify application per host, named by its `id` (except the `windows` and `external` groups' hosts), plus the shared `Proxmox` and `Kubernetes` ones, through Gotify's API with the `admin` user's `gotify.default_user_pass`, and takes their tokens from there.

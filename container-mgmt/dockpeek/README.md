# DockPeek

Easily access your Docker container web interfaces and keep them up to date — across all your hosts.

- ~~Official site~~
- [Source repository](https://github.com/dockpeek/dockpeek)
- ~~Documentation~~
- [Image repo](https://hub.docker.com/r/dockpeek/dockpeek)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |dockpeek_secret_key|all|M|A randomly generated secret|
    |dockpeek_username|all|M|The login username|
    |dockpeek_password|all|M|The login password|
    |port_dockpeek|all|M|The port of the Docker socket proxy on each host that Dockpeek connects to|

### Deploy the central component

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook container-mgmt/dockpeek/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

1. Deploy a docker socket proxy for each remote host, no agents required/possible

## Metrics, Alerts, Notifications

## Commands

## Notable comments

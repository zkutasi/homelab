# Scanopy

Network diagrams that update themselves

- [Official site](https://scanopy.net/)
- [Source repository](https://github.com/scanopy/scanopy)
- [Documentation](https://scanopy.net/docs/)
- [Image repo](https://github.com/scanopy/scanopy/pkgs/container/scanopy%2Fdaemon)
- ~~Other sites~~

## The setup

Deploy Agents to everywhere and deploy the Server into Kubernetes.

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |scanopy_network_id|all|M|The Network ID the agents will report against|
    |scanopy_api_key|all|M|An API key for daemons to communicate with Scanopy Server|
    |scanopy_server_host|all|M|The URL of the Scanopy server, with its port|
    |scanopy_database_password|all|M|The Postgres database password|
    |port_scanopy_daemon|all|M|The host port of the Scanopy daemons|

### Deploy the central server

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/network/discovery/scanopy/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment of the central server

1. Go to the UI:
    1. Register and log in
    2. Go to `Networks` where you shall see one called `My Network`, note its ID and add it to the Ansible inventory as `scanopy_network_id`.
    3. Generate a new API key for the daemons and add it to the Ansible inventory as `scanopy_api_key`.

### Deploy the agents

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/network/discovery/scanopy/agents/deploy-scanopy.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

# Komodo

A tool to build and deploy software on many servers

- [Official site](https://komo.do/)
- [Source repository](https://github.com/moghtech/komodo)
- [Documentation](https://komo.do/docs/intro)
- Image repo:
  - [Core](https://hub.docker.com/r/moghtech/komodo-core)
  - [Periphery](https://hub.docker.com/r/moghtech/komodo-periphery)
- ~~Other sites~~

## The setup

Run the Komodo server in Kubernetes and attach into the remote Docker hosts via Komodo's Periphery agent. No Kubernetes support yet though to manage those containers.

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |komodo_hostname|all|M|The URL of the Komodo service, to access its REST API|
    |komodo_database_password|all|M|The database password|
    |komodo_database_root_password|all|M|The MongoDB root password|
    |komodo_api_key|all|M|An API key generated on the Komodo UI, to access its REST API|
    |komodo_api_secret|all|M|The secret generated together with that Komodo API key|
    |port_komodo_periphery|all|M|The host port of the Komodo Periphery agents|

### Deploy the central component

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook container-mgmt/komodo/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment of the central component

1. After going to the URL, enter your wanted credentials and hit the "Sign Up" button
2. Generate an access token to access the REST API:
    1. Log into the UI
    2. Go to Settings -> Profile -> API Keys, and add a new one, two things will be generated an API Key and a Secret
    3. Place this API Key & Secret into the inventory as `komodo_api_key` and `komodo_api_secret` into the `all` group_vars file

### Deploy the agents

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook container-mgmt/komodo/agents/deploy-komodo-periphery.yaml --no-check
    ```

### Post deployment

1. Register all of the hosts and existing stacks on the REST API

    ```bash
    ./common-ansible-run-playbook.sh --playbook container-mgmt/komodo/configure-komodo.yaml --no-check
    ```

## Metrics, Alerts, Notifications

## Commands

## Notable comments

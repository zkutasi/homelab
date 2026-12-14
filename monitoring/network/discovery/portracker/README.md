# Portracker

An open source, self-hosted, real-time port monitoring and discovery tool.

- ~~Official site~~
- [Source repository](https://github.com/mostafa-wahied/portracker)
- ~~Documentation~~
- [Image repo](https://hub.docker.com/r/mostafawahied/portracker)
- ~~Other sites~~

## The setup

Deploy the central GUI in the Kubernetes cluster and deploy to each Peer Host the app again, with connectivity to the central server.

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |portracker.port|all|M|The host port of the Portracker agents|
    |portracker.hostname|all|M|The URL of the central Portracker, which the peers communicate with|

### Deploy the central UI

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/network/discovery/portracker/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Deploy the peer hosts

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/network/discovery/portracker/agents/deploy-portracker.yaml --no-check
    ```

### Post deployment

1. Register the agents; the servers of hosts no longer in the `docker` group are deleted

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/network/discovery/portracker/configure-portracker.yaml --no-check
    ```

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- `portracker-agent` has no healthcheck in its compose file, as its image defines one
- Undeploying the agents leaves their servers in Portracker; the configure playbook deletes them once their hosts have left the `docker` group. Only peers on `portracker.port` are its kind: the `local` server and peers of another port, such as ones added on the UI, stay.
  - Deleting a server also deletes what Portracker keeps for it: its notes and ignored ports.

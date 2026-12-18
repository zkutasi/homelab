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
    |komodo.hostname|all|M|The URL of the Komodo service, to access its REST API|
    |komodo.database_password|all|M|The database password, 12 letters and digits, e.g. from the generator in the root README's secrets section|
    |komodo.database_root_password|all|M|The MongoDB root password, 12 letters and digits, e.g. from the generator in the root README's secrets section|
    |komodo.admin_username|all|M|The username of the first Komodo admin, created on the first start; the configure playbook logs in with it|
    |komodo.admin_password|all|M|The password of that Komodo admin|
    |komodo.port_periphery|all|M|The host port of the Komodo Periphery agents|

### Deploy the central component

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook container-mgmt/komodo/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Deploy the agents

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook container-mgmt/komodo/agents/deploy-komodo-periphery.yaml --no-check
    ```

### Post deployment

1. Register all of the hosts and existing stacks on the REST API; the servers of hosts no longer in the `docker` group, and the stacks whose compose folder or server is gone, are deleted

    ```bash
    ./common-ansible-run-playbook.sh --playbook container-mgmt/komodo/configure-komodo.yaml --no-check
    ```

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- The first admin is created from `komodo.admin_username` and `komodo.admin_password` on the first start, and sign-up is closed: further users are created by the admin in the UI.
- The configure playbook logs in as that admin and uses the returned token, so no API key is created on the UI.
- Undeploying the agents or an App leaves their servers and stacks in Komodo; the configure playbook deletes them once their hosts have left the `docker` group or their compose folders are gone. Only its own kind goes: servers on `komodo.port_periphery`, and stacks with their files on the host.
  - Deleting a server only detaches its stacks; nothing on the host changes. The playbook deletes them in the same run, as they have no server left.
  - Komodo takes a stack down before deleting it while it is up, so only stacks that are down or unknown are deleted: a stack that is still up stays until its containers are gone.
  - The stacks of hosts left out by `--limit`, or unreachable, stay, as their folders weren't listed.

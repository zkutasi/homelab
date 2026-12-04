# Ntfy

Send push notifications to your phone or desktop using PUT/POST

- [Official site](https://ntfy.sh/)
- [Source repository](https://github.com/binwiederhier/ntfy)
- [Documentation](https://docs.ntfy.sh/)
- [Image repo](https://hub.docker.com/r/binwiederhier/ntfy)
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
    ./common-ansible-run-playbook.sh --playbook notifications/ntfy/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- The unique thing here is that we can define in the send the target topic, but cannot identify ourselves via a token for example. Formally topics could represent the sender, but the idea behind topics is more like to distinguish between the types of messages.

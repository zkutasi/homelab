# Arpwatch

Arpwatch maintains a database of Ethernet MAC addresses seen on the network, with their associated IP pairs. Alerts the system administrator via e-mail if any change happens, such as new station/activity, flip-flops, changed and reused old addresses.

- [Official site](https://www.kali.org/tools/arpwatch/)
- ~~Source repository~~
- ~~Documentation~~
- ~~Image repo~~
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |arpwatch_interface|host|M|The network interface to listen on (e.g. `eth0`)|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/network/discovery/arpwatch/deploy-arpwatch.yaml --no-check
    ```

### Post deployment

1. Configure with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/network/discovery/arpwatch/configure-arpwatch.yaml --no-check
    ```

## Metrics, Alerts, Notifications

## Commands

## Notable comments

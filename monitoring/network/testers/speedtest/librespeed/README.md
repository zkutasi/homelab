# LibreSpeed

Self-hosted Speed Test for HTML5 and more. Easy setup, examples, configurable, mobile friendly. Supports PHP, Node, Multiple servers, and more

- [Official site](https://librespeed.org/)
- [Source repository](https://github.com/librespeed/speedtest)
- ~~Documentation~~
- [Image repo](https://github.com/librespeed/speedtest/pkgs/container/speedtest)
- ~~Other sites~~

## The setup

To use this tool, one really needs remote servers to test against, the frontend is just a shell and standalone mode is not really testing the internet speeds with 0 servers given.

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |port_librespeed|all|M|The host port of the LibreSpeed web UI|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/network/testers/speedtest/librespeed/deploy-librespeed.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

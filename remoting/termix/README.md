# Termix

Self-hosted SSH and remote desktop management.

- [Official site](https://termix.site/)
- [Source repository](https://github.com/Termix-SSH/Termix)
- [Documentation](https://docs.termix.site/)
- [Image repo](https://github.com/users/lukegus/packages/container/package/termix)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |termix.port|all|M|The host port of the Termix web UI|
    |termix.port_guacd|all|M|The host port of the bundled Guacamole daemon (guacd)|
    |termix.rdp|all|O|Whether to run the bundled Guacamole daemon (guacd) too, which Termix needs for RDP. Default is false|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook remoting/termix/deploy-termix.yaml --no-check
    ```

### Post deployment

1. Generate an importable hosts file from the Ansible inventory: every Linux host gets an SSH connection, sorted into docker, proxmox and kubernetes folders

    ```bash
    ./common-ansible-run-playbook.sh --playbook remoting/termix/generate-hosts-json.yaml --no-check
    ```

2. Import the generated `remoting/termix/termix_hosts.json` on the Termix UI

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- With fail2ban's SSH jail, if it is set to `mode=aggressive`, the connectivity check trips the ban. Either turn off the connectivity check on hosts you use fail2ban with this mode, or turn back to the normal mode.
- `termix` has no healthcheck in its compose file, as its image defines one

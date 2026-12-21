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
    |termix.admin_password|all|M|The password of Termix's admin user, which `configure-termix.yaml` creates on a fresh install and signs in with|
    |termix.admin_username|all|M|The username of Termix's admin user, the first user, which `configure-termix.yaml` creates on a fresh install. Termix makes its first user the admin|
    |termix.port|all|M|The host port of the Termix web UI|
    |termix.port_guacd|all|M|The host port of the bundled Guacamole daemon (guacd)|
    |termix.rdp|all|O|Whether to run the bundled Guacamole daemon (guacd) too, which Termix needs for RDP. Default is false|
    |termix_status_check|host|O|Whether Termix pings the host's SSH port every minute for its status (default true); false where fail2ban's SSH jail runs in `mode=aggressive`|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook remoting/termix/deploy-termix.yaml --no-check
    ```

### Post deployment

1. Create the admin user on a fresh install, turn off self-registration, and import the hosts from the Ansible inventory: every Linux host gets an SSH connection, sorted into docker, proxmox and kubernetes folders. A host Termix already has (same IP, port and username) is updated

    ```bash
    ./common-ansible-run-playbook.sh --playbook remoting/termix/configure-termix.yaml --no-check
    ```

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- Termix's status check opens a TCP connection to each host's SSH port every minute, without an SSH handshake, which fail2ban's SSH jail bans in `mode=aggressive`. Set `termix_status_check: false` on such hosts; a check turned off by hand in Termix's UI comes back with the next `configure-termix.yaml` run, as the import overwrites the hosts it updates.
- `termix` has no healthcheck in its compose file, as its image defines one
- Self-registration is on by default, and a registered user can add SSH hosts of their own, which Termix connects to from the control server; `configure-termix.yaml` turns it off. The playbook signs in with the admin's password, so it can't work with TOTP turned on for that user
- `generate-hosts-json.yaml` writes the same hosts to `remoting/termix/termix_hosts.json` without importing them, e.g. to check them first. The file holds the hosts' SSH passwords; git ignores it

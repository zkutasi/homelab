# BorgUI

Replace complex Borg Backup terminal commands with a beautiful web UI. Create, schedule, and restore backups with just a few clicks.

- [Official site](https://borgui.com/)
- [Source repository](https://github.com/karanhudia/borg-ui)
- [Documentation](https://docs.borgui.com/)
- [Image repo](https://hub.docker.com/r/ainullcode/borg-ui)
- ~~Other sites~~

## The setup

I only use the repository monitoring capabilities, as Borgmatic handles my daily backups perfectly fine.

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |borgui.username|all|M|The Borg UI login username, `admin`, the only user Borg UI creates on the first start|
    |borgui.password|all|M|The password of Borg UI's `admin` user, created on the first start; the configure playbook logs in with it|
    |borgui.port|all|M|The host port of the Borg UI web UI|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook backups/borg/borgui/deploy-borgui.yaml --no-check
    ```

### Post deployment

1. Register the Borgwarehouse repositories in Borg UI; the entries whose BorgWarehouse repository is gone are deleted

    ```bash
    ./common-ansible-run-playbook.sh --playbook backups/borg/borgui/configure-borgui-from-borgwarehouse.yaml --no-check
    ```

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- `borgui` has no healthcheck in its compose file, as its image defines one
- Borg UI creates its `admin` user on the first start only, with `borgui.password` (`INITIAL_ADMIN_PASSWORD`); a later change of the variable doesn't reach it, so change the password on the UI too
- The configure playbook deletes only the entries of its own kind (`observe` mode, path under `/repos/`), so repositories added on the UI another way stay
- Deleting an entry removes it from Borg UI only, together with its script links; the backup data stays in BorgWarehouse

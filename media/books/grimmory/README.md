# Grimmory

A self-hosted library for your ebooks, comics, and audiobooks. Grimmory is an independent community fork of [BookLore](https://github.com/booklore-app/booklore).

- [Official site](https://grimmory.org/)
- [Source repository](https://github.com/grimmory-tools/grimmory)
- [Documentation](https://grimmory.org/docs/getting-started/)
- [Image repo](https://hub.docker.com/r/grimmory/grimmory)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |grimmory.db_root_password|all|M|The DB root password, 12 letters and digits, e.g. from the generator in the root README's secrets section|
    |grimmory.db_user_password|all|M|The DB user password, 12 letters and digits, e.g. from the generator in the root README's secrets section|
    |grimmory.port|all|M|The host port of the Grimmory web UI|
    |grimmory.port_mariadb|all|M|The host port of the Grimmory MariaDB database|

### Deploy the app

```bash
./common-ansible-run-playbook.sh --playbook media/books/grimmory/deploy-grimmory.yaml --no-check
```

Wait patiently for the database init/migration script to finish. It could take minutes.

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- Since it is written in Java, the memory footprint is a bit higher than usual.

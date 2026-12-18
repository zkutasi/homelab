# Ampache

A web based audio/video streaming application and file manager allowing you to access your music & videos from anywhere, using almost any internet enabled device.

- ~~Official site~~
- [Source repository](https://github.com/ampache/ampache)
- [Documentation](https://ampache.org/docs)
- [Image repo](https://hub.docker.com/r/ampache/ampache)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |ampache.admin_password|all|M|The password of Ampache's `admin` user, created on the first start|
    |ampache.db_password|all|M|The password of the `ampache` database user, 12 letters and digits, e.g. from the generator in the root README's secrets section|
    |ampache.mysql_password|all|M|The password of the bundled MariaDB's `admin` user, 12 letters and digits, e.g. from the generator in the root README's secrets section|
    |ampache.port|all|M|The host port of the Ampache web UI|
    |email_full|all|M|The email address used to send (and receive) notification emails. Ampache gives it to its admin user|

### Deploy the app

```bash
./common-ansible-run-playbook.sh --playbook media/music/ampache/deploy-ampache.yaml --no-check
```

### Post deployment

1. The first start installs Ampache by itself, from the inventory. Log in as `admin` with `ampache.admin_password`.

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- Ampache has no self-registration: `allow_public_registration` stays commented out in the generated `ampache.cfg.php`, so only the admin adds users. Only local accounts sign in (`auth_methods = "mysql"`)

# PatchMon

Linux Patch Management & Automation Platform

- [Official site](https://patchmon.net/)
- [Source repository](https://github.com/PatchMon/PatchMon)
- [Documentation](https://patchmon.net/docs)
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
    |patchmon.redis_password|all|M|A random password for the bundled Redis instance, 12 letters and digits, e.g. from the generator in the root README's secrets section|
    |patchmon.database_password|all|M|The Postgres database password, 12 letters and digits, e.g. from the generator in the root README's secrets section|
    |patchmon.jwt_secret|all|M|A random secret, 128 letters and digits, e.g. from the generator in the root README's secrets section|
    |patchmon.admin_username|all|M|PatchMon's admin user, which `configure-patchmon.yaml` creates on a fresh install, and with which the agents playbook creates the hosts that lack the agent and gets their credentials|
    |patchmon.admin_password|all|M|The password of PatchMon's admin user, at least 8 characters with an uppercase letter, a lowercase letter, a digit and a special character, e.g. 32 letters and digits from the generator in the root README's secrets section, followed by `Aa1!`|
    |patchmon.admin_email|all|M|The e-mail address of PatchMon's admin user|
    |patchmon.admin_first_name|all|O|The first name of PatchMon's admin user. Defaults to `Admin`|
    |patchmon.admin_last_name|all|O|The last name of PatchMon's admin user. Defaults to `User`|
    |patchmon.url|all|M|The URL the app is reached on, without a trailing slash; the browser origin (`CORS_ORIGIN`), its host name the agents connect to (`SERVER_HOST`), and the API the configure and agents playbooks call|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/updates/patchmon/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

1. Create the admin user. It is skipped when PatchMon already has an admin

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/updates/patchmon/central/configure-patchmon.yaml --no-check
    ```

2. Install the agent on every `linuxselfmanaged` host except the `external` ones that lack it: the playbook creates each of them in PatchMon (or gives a host PatchMon already lists new credentials), then runs that host's installer

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/updates/patchmon/agents/deploy-patchmon-agent.yaml --no-check
    ```

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- A host counts as having the agent when it has `/etc/patchmon/credentials.yml`; to enrol it again, remove the agent first (PatchMon's `remove` script), then rerun the agents playbook.
- A host's name in PatchMon is its `id`.
- Self-registration is off by default (Settings → Users), and new users get the `user` role when it is turned on; the playbooks leave it as it is

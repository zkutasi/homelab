# Immich

High performance self-hosted photo and video management solution.

- [Official site](https://immich.app/)
- [Source repository](https://github.com/immich-app/immich)
- [Documentation](https://docs.immich.app/overview/quick-start/)
- Image repo:
  - [Immich Server](https://github.com/immich-app/immich/pkgs/container/immich-server)
  - [Immich Machine Learning](https://github.com/immich-app/immich/pkgs/container/immich-machine-learning)
  - [Postgres (Immich fork)](https://github.com/immich-app/postgres/pkgs/container/postgres)
- ~~Other sites~~

Immich Power Tools - An unofficial immich client to provide better tools to organize and manage your immich account. Building it to speed up your workflows in Immich to organize your people and albums.

- ~~Official site~~
- [Source repository](https://github.com/immich-power-tools/immich-power-tools)
- ~~Documentation~~
- [Image repo](https://github.com/immich-power-tools/immich-power-tools/pkgs/container/immich-power-tools)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |immich.admin_email|all|M|The e-mail address of the admin user that `configure-immich.yaml` creates on a fresh install, also its login|
    |immich.admin_name|all|O|The display name of that admin user. Defaults to `Admin`|
    |immich.admin_password|all|M|The password of that admin user, 32 letters and digits, e.g. from the generator in the root README's secrets section|
    |immich.db_password|all|M|The postgres database password, 12 letters and digits, e.g. from the generator in the root README's secrets section|
    |immich.api_key|all|M|API key for external apps to access Immich|
    |immich.port|all|M|The host port of the Immich web UI|
    |immich.port_power_tools|all|M|The host port of the Immich Power Tools web UI|
    |mounts.photos|host|O|The input/original photos folders, a list to mount into the container. Unlike the `to` row says, Immich mounts each folder at its `to` as is, an absolute path, usually the same as `from`: its external libraries' import paths, stored in its database, point there, so these mount points must not change|
    |mounts.photos.from||M|The folder on the host|
    |mounts.photos.to||M|Where the folder appears inside the container, under its photos folder (e.g. `library`)|

### Deploy the app

```bash
./common-ansible-run-playbook.sh --playbook media/photos/immich/deploy-immich.yaml --no-check
```

Then create the admin user. It is skipped when Immich already has an admin

```bash
./common-ansible-run-playbook.sh --playbook media/photos/immich/configure-immich.yaml --no-check
```

Then Navigate to the User Settings, and generate an API key and set it as well.

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- `immich-server`, `immich-machine-learning` and `database` have no healthcheck in their compose file, as their images define one
- `immich.api_key` stays a manual step: Immich's API generates a key and returns it only once, so a playbook couldn't create it idempotently without keeping it outside the inventory.
- Immich has no self-registration: its admin sign-up works only while no admin exists, and only an admin adds users. OAuth sign-ins would create users (auto register is on by default), and OAuth is off

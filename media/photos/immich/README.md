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
    |immich_db_password|all|M|The postgres database password|
    |immich_api_key|all|M|API key for external apps to access Immich|
    |port_immich|all|M|The host port of the Immich web UI|
    |port_immich_power_tools|all|M|The host port of the Immich Power Tools web UI|
    |photos_mounts|host|O|The input/original photos folders, a list to mount into the container. Unlike the `to` row says, Immich mounts each folder at its `to` as is, an absolute path, usually the same as `from`: its external libraries' import paths, stored in its database, point there, so these mount points must not change|
    |photos_mounts.from||M|The folder on the host|
    |photos_mounts.to||M|Where the folder appears inside the container, under its photos folder (e.g. `library`)|

### Deploy the app

```bash
./common-ansible-run-playbook.sh --playbook media/photos/immich/deploy-immich.yaml --no-check
```

Then Navigate to the User Settings, and generate an API key and set it as well.

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- `immich-server`, `immich-machine-learning` and `database` have no healthcheck in their compose file, as their images define one
- `immich_api_key` stays a manual step: Immich's API generates a key and returns it only once, so a playbook couldn't create it idempotently without keeping it outside the inventory.

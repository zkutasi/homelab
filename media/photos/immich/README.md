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

1. Add the following variables into the `all` group_vars file:

    |Name|Mandatory/Optional|Details|
    |----|------------------|-------|
    |immich_db_password|M|The postgres database password|
    |immich_api_key|M|API key for external apps to access Immich|
    |port_immich|M|The host port of the Immich web UI|
    |port_immich_power_tools|M|The host port of the Immich Power Tools web UI|

2. For each Ansible host, the following variables can be set

    |Name|Mandatory/Optional|Details|
    |----|------------------|-------|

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

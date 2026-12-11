# Koito

A modern, themeable scrobbler that you can use with any program that scrobbles to a custom ListenBrainz URL

- [Official site](https://koito.io/)
- [Source repository](https://github.com/gabehf/koito)
- [Documentation](https://koito.io/guides/installation/)
- [Image repo](https://hub.docker.com/r/gabehf/koito)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |koito.apikey|all|O|A Koito API key, generated on the Koito UI. If not set, scrobbling to Koito is disabled|
    |koito.endpoint_url|all|O|The Koito endpoint URL, needed together with `koito.apikey`|
    |koito.port|all|M|The host port of the Koito web UI|

### Deploy the app

```bash
./common-ansible-run-playbook.sh --playbook media/music/koito/deploy-koito.yaml --no-check
```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- `koito.apikey` stays a manual step: Koito can't take a chosen key value, so a key is made on the UI (Settings, API Keys) and copied into the inventory.

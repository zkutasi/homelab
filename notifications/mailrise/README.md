# Mailrise

An SMTP gateway for Apprise notifications.

- [Official site](https://mailrise.xyz/)
- ~~Source repository~~
- ~~Documentation~~
- [Image repo](https://hub.docker.com/r/yoryan/mailrise)
- ~~Other sites~~

## The setup

Legacy apps using sendmail for example should send the messages into this SMTP proxy, which in turn creates Apprise notifications and spread the notifications accordingly.

## Prerequisites

1. Apprise installed
2. Mail system is set up (`setup-mail.yaml`)

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |mailrise.port|all|M|The port of the Mailrise SMTP server|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook notifications/mailrise/deploy-mailrise.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- The current config mandates that `<HOSTNAME>@mailrise.xyz` to be used as the recipient of any email

# Nutify

Modern web-based UPS monitoring system with real-time data visualization, alerts, and comprehensive reporting. Docker-ready with multi-architecture support.

- ~~Official site~~
- [Source repository](https://github.com/DartSteven/Nutify)
- ~~Documentation~~
- [Image repo](https://hub.docker.com/r/dartsteven/nutify)
- ~~Other sites~~

## The setup

The UPS is plugged into one of the Synology NAS Hosts. I am using the Synology DSM built in NUT Server as it works, unlike the dockerized one (due to some USB permission issues I was unable yet to solve)

## Prerequisites

- UPS Plugged into the host

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |nutify_secret_key|all|M|A string of at least 32 characters to encrypt the database with, e.g. from `openssl rand -hex 32`|
    |port_nutify_web|all|O|The port of the Nutify web UI (5050 by default)|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/nut/nutify/deploy-nutify.yaml --no-check
    ```

### Post deployment

1. Go to the Web UI and complete the Setup with the Wizard.

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- I was unable to use the dockerized NUT Server, as for some yet unknown reason the USB device was not fully visible and I got the infamous `Can't claim USB device [XXXX:XXXX]@0/0/0: Entity not found`, although I mapped in the devices, used the cgroups and the Wizard was able to find my UPS. But then the config check part failed 100%. So I just use Nutify to scrape info from the Synology NUT Server, which works.
- I have chosen `network_mode=host`, because otherwise I would need to give a very specific IP address to the Synology NUT Server as allowed remote hosts.

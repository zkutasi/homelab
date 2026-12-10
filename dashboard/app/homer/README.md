# Homer

Homer is a dead simple static HOMepage for your servER (or anything else) to keep your services and favorite links on hand, based on a simple yaml configuration file.

- [Official site](https://homer-demo.netlify.app/)
- [Source repository](https://github.com/bastienwirtz/homer)
- ~~Documentation~~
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
    |pihole.apikey|all|O|The API key (app password) of the Primary Pi-hole instance, generated on its web UI. If not set, the Pi-hole service is shown as a plain Ping item|
    |homer.port|all|M|The host port of the Homer web UI|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook dashboard/app/homer/deploy-homer.yaml --no-check
    ```

### Post deployment

1. Generate the dashboard configuration, including an entry for every service exposed through the Kubernetes ingress. Re-run it whenever services are added or removed.

    ```bash
    ./common-ansible-run-playbook.sh --playbook dashboard/app/homer/configure-homer.yaml --no-check
    ```

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- Smart cards are unique widgets to represent specific things on a card, however it is only possible to attach one to every card. Since `Ping` is a smart card, it is not possible to ping & display something more meaningful.
- The smartcards are very limited, usually they show one single info only. In case of Emby for example it only shows one library type's number of elements. No way to show more data in a wider card.
- CORS is very fundamental for Homer, the remote services shall be configured properly for CORS to function. Mixed content still is not allowed though.
- The `Ping` widget seems very limited: more often than not it cannot show a service as online, due to either CORS issues or Unauthorized access problems, but sometimes the reason was simply not found.
- `homer` has no healthcheck in its compose file, as its image defines one

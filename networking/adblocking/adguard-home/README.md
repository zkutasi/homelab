# Adguard Home

Network-wide ads & trackers blocking DNS server

- [Official site](https://adguard.com/adguard-home/overview.html)
- [Source repository](https://github.com/AdguardTeam/AdguardHome)
- [Documentation](https://github.com/AdguardTeam/AdGuardHome/wiki)
- [Image repo](https://hub.docker.com/r/adguard/adguardhome)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |adguardhome.docker_network_3digit|all|M|The used docker network between AdguardHome and Unbound. Only give the first 3 digits, the last digit is not needed.|
    |adguardhome.port_init_webui_http|all|M|The host port of the AdGuard Home first-time setup web UI|
    |adguardhome.port_unbound|all|M|The host port of the bundled Unbound DNS resolver (TCP and UDP)|
    |adguardhome.port_webui_http|all|M|The host port of the AdGuard Home web UI over HTTP|
    |adguardhome.port_webui_https|all|M|The host port of the AdGuard Home web UI over HTTPS|

### Deploy the app

1. Prepare the host: switch off the built-in Stub DNS resolver that would prevent to attach to port 53, and raise the socket buffer limits to what Unbound asks for

    ```bash
    ./common-ansible-run-playbook.sh --playbook networking/adblocking/configure-dnsserver-host.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook networking/adblocking/adguard-home/deploy-adguard-home.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- AdGuard Home runs as root: on its first launch (no `AdGuardHome.yaml` yet) it exits unless it is root or has the ambient `CAP_NET_BIND_SERVICE` capability, which Docker doesn't give a non-root user (still so in v1.0.0).

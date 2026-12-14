# Caddy

Fast and extensible multi-platform HTTP/1-2-3 web server with automatic HTTPS

- [Official site](https://caddyserver.com/)
- [Source repository](https://github.com/caddyserver/caddy)
- [Documentation](https://caddyserver.com/docs/)
- [Image repo](https://hub.docker.com/_/caddy)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |caddy.port_api|all|M|The host port of the Caddy admin API, also serving its metrics|
    |reverseproxy.port_http|all|M|The host port of the reverse proxy over HTTP|
    |reverseproxy.port_https|all|M|The host port of the reverse proxy over HTTPS (TCP and UDP)|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook networking/reverse-proxy/caddy/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook networking/reverse-proxy/caddy/deploy-caddy.yaml --no-check
    ```

### Post deployment

1. After deployment, the Caddyfile is also templated out. But still, the local DNS has to be set up. It can be done with Pi-hole's playbook, which also deletes the CNAMEs of services no longer exposed:

    ```bash
    ./common-ansible-run-playbook.sh --playbook networking/adblocking/pihole/configure-pihole.yaml --no-check
    ```

## Metrics, Alerts, Notifications

1. Deploy the Prometheus configs locally

    ```bash
    ./deploy-k8s.sh
    ```

2. Load in any of the matching Grafana dashboards

    - [22870](https://grafana.com/grafana/dashboards/22870-caddy/)

## Commands

- Re-apply the Caddyfile and the local DNS entries in one go, for example after adding a new exposed service

    ```bash
    ./common-ansible-run-playbook.sh --playbook networking/reverse-proxy/caddy/update-caddy-config.yaml --no-check
    ```

## Notable comments

- For TLS certificates generated: There will be an intermediate certificate generated, that has a validity of `7d` (default, configurable), and a leaf certificate generated that has a validity of `12h` (default, configurable per route only). The renewal window is set to `33%` (default, configurable), meaning `4h` before the expiration the leaf cert will be renewed. This might be a problem to spot non-renewing certs, but makes sure that stolen certs are not valid for too long. Since all of the certs are managed by Caddy, if one goes down all goes down... so it is pointless to monitor them. Monitor Caddy instead with a single monitor.
- The Pi-hole CNAMEs of the exposed services are written by Pi-hole's `configure-pihole.yaml`, together with the other local DNS entries, so all the CNAMEs have one owner and change in one config change

# DockPeek

Easily access your Docker container web interfaces and keep them up to date — across all your hosts.

- ~~Official site~~
- [Source repository](https://github.com/dockpeek/dockpeek)
- ~~Documentation~~
- [Image repo](https://hub.docker.com/r/dockpeek/dockpeek)
- ~~Other sites~~

## The setup

## Prerequisites

The [read-only Docker socket proxy](../../basics/docker/docker-socket-proxy/readonly/README.md) runs on every `docker` host; Dockpeek has no agents and reads each host through it:

```bash
./common-ansible-run-playbook.sh --playbook basics/docker/docker-socket-proxy/readonly/deploy-docker-socket-proxy-readonly.yaml --no-check
```

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |dockpeek.secret_key|all|M|A random secret, 64 letters and digits, e.g. from the generator in the root README's secrets section|
    |dockpeek.username|all|M|The login username|
    |dockpeek.password|all|M|The login password|
    |dockpeek.port|all|M|The port of the Docker socket proxy on each host that Dockpeek connects to, the same as `docker.port_socket_proxy`|

### Deploy the central component

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook container-mgmt/dockpeek/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

## Metrics, Alerts, Notifications

## Commands

## Notable comments

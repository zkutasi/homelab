# docker-socket-proxy (readonly)

This deploys a Host-wide read-only instance of the docker-socket-proxy. If anything more complex is needed, consider deploying a specific one per app.

- ~~Official site~~
- [Source repository](https://github.com/wollomatic/socket-proxy)
- ~~Documentation~~
- [Image repo](https://hub.docker.com/r/wollomatic/socket-proxy)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |docker.port_socket_proxy|all|M|The host port of the read-only Docker socket proxy|

### Deploy the app

```bash
./common-ansible-run-playbook.sh --playbook basics/docker/docker-socket-proxy/readonly/deploy-docker-socket-proxy-readonly.yaml --no-check
```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

# DryDock

Open source container update monitoring — 23 registries, 20 notification triggers, audit log, OIDC auth, Prometheus metrics, and a modern dashboard.

- [Official site](https://drydock.codeswhat.com/)
- [Source repository](https://github.com/CodesWhat/drydock)
- [Documentation](https://getdrydock.com/docs)
- [Image repo](https://hub.docker.com/r/codeswhat/drydock)
- ~~Other sites~~

## The setup

## Prerequisites

The [read-only Docker socket proxy](../../../basics/docker/docker-socket-proxy/readonly/README.md) runs on every `docker` host; Drydock has no agents and reads each host through it:

```bash
./common-ansible-run-playbook.sh --playbook basics/docker/docker-socket-proxy/readonly/deploy-docker-socket-proxy-readonly.yaml --no-check
```

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |port_drydock|all|M|The port of the Docker socket proxy on each host that Drydock connects to, the same as `port_docker_socket_proxy`|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/image-version-checker/drydock/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

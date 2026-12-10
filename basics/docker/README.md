# Docker

Docker is an open platform for developing, shipping, and running applications.

- [Official site](https://www.docker.com/)
- [Source repository](https://github.com/moby/moby)
- [Documentation](https://docs.docker.com/)
- ~~Image repo~~
- ~~Other sites~~

## The setup

Docker is installed on every host in the `docker` group. The daemon is configured via `daemon.json`:

- IPv6 enabled
- Fixed address pools
- Log rotation (5x 10MB, compressed)
- Live-restore
- Prometheus metrics endpoint.

On Synology, Docker and Docker Compose come from DSM (Container Manager); only sudoless usage is set up.

## Prerequisites

## Usage

### Ansible inventory setup

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |docker.port_daemon_metrics|all|M|The host port of the Docker daemon metrics endpoint|
    |docker.cli_path|host|M|The path of the docker CLI on the host (e.g. `/usr/bin/docker`; elsewhere on Synology devices, where it is not on the PATH)|
    |docker.compose_files_group|host|O|The group (name or GID) of the folders and files created for Docker apps on the host. Default is the Ansible user's primary group, the one the containers run with|
    |docker.compose_files_owner|host|O|The owner (user name or UID) of the folders and files created for Docker apps on the host. Default is the Ansible user|
    |docker.compose_ipv6|host|O|Whether Docker Apps that support it get their own IPv6-enabled network on the host. Each such App then also needs its own IPv6 subnet variable set. Default is false|
    |docker_compose_rootdir|host|M|The folder on the host under which each Docker App gets its own folder (e.g. `"{{ ansible_user_dir }}/docker-compose"`)|
    |docker.data_root|host|O|The folder where docker stores its data. Default is /var/lib/docker (`/volume1/@docker` on Synology devices)|
    |docker.docker_group_id|host|M|The group ID (GID) of the `docker` group on the host, see `getent group docker`|
    |docker_ipv6_ula_subnet|host|M|The IPv6 ULA subnet for the default docker bridge network (e.g. `fd00:dead:beef::/48`)|
    |docker.is_slave_mount_allowed|host|O|Whether the host allows mounting `/` into containers with slave propagation (`rslave`). Default is true; set it to false on hosts that do not support it (e.g. Synology devices)|
    |docker.with_sudo|host|M|Whether docker requires sudo to be executed (`false` once sudoless docker is set up)|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook basics/docker/setup-docker.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook basics/docker/generate-configuration.yaml --no-check
    ```

2. Deploy the Prometheus configs locally

    ```bash
    ./deploy-k8s.sh
    ```

## Commands

- Start all docker compose stacks on all docker hosts (for example after a reboot or an outage)

    ```bash
    ./common-ansible-run-playbook.sh --playbook basics/docker/start-all-compose-stacks.yaml --no-check
    ```

## Notable comments

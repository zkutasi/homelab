# NtopNG

Web-based Traffic and Cybersecurity Network Traffic Monitoring

- [Official site](https://www.ntop.org/products/traffic-analysis/ntopng/)
- [Source repository](https://github.com/ntop/ntopng/)
- [Documentation](https://www.ntop.org/guides/ntopng/)
- [Image repo](https://hub.docker.com/r/ntop/ntopng)
- ~~Other sites~~

## The setup

On the router-side that transfers all ingress and egress traffic into the local network, I have selected the port connected to my router and mirrored it onto the one next to it. Then a network appliance miniPC is placed there, whose sole purpose is to provide network-insights network-wide based on that mirrored traffic.

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |ntopng.admin_password|all|M|The password of ntopng's `admin` user, 16 letters and digits, e.g. from the generator in the root README's secrets section. `configure-ntopng.yaml` sets it|
    |ntopng.redis_password|all|M|A random password for the bundled Redis instance, 12 letters and digits, e.g. from the generator in the root README's secrets section|
    |ntopng.port_redis|all|M|The local host port of the ntopng Redis database|
    |ntopng.interface|host|M|The interface to listen on|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/network/netflow/ntopng/deploy-ntopng.yaml --no-check
    ```

2. Set the admin password from the inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/network/netflow/ntopng/configure-ntopng.yaml --no-check
    ```

### Post deployment

1. Log in as `admin` with `ntopng.admin_password`.

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- ntopng opens the capture as root, then runs as the image's own `ntopng` user.
  - That user's uid and gid come from the Debian package in the image and change between image builds (994:989 in early 2026, 999:995 at the current digest). After an image update, check that `ntopng/` on the host belongs to the new `docker exec ntopng id ntopng`, and chown it if not; otherwise ntopng can't write its data.
- ntopng keeps the admin password as its unsalted MD5 in Redis, and creates `admin/admin` at its first start when there is none. `configure-ntopng.yaml` writes the inventory's password there, so a password changed in the UI is put back by its next run.
- ntopng and the bundled Valkey read their settings, the Redis password included, from `ntopng.conf` and `valkey.conf` (mode 0600, rendered from `config/templates/`), not from their command lines, so the password stays out of `ps`. Valkey reads its file as the image's `valkey` user (uid 999), which owns it.

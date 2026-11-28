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

1. Add the following variables into the `all` group_vars file:

    |Name|Mandatory/Optional|Details|
    |----|------------------|-------|
    |ntopng_redis_password|M|A randomly generated password for the bundled Redis instance|
    |port_ntopng_redis|M|The local host port of the ntopng Redis database|

2. For each Ansible host, the following variables can be set

    |Name|Mandatory/Optional|Details|
    |----|------------------|-------|
    |ntopng_interface|M|The interface to listen on|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/network/netflow/ntopng/deploy-ntopng.yaml --no-check
    ```

### Post deployment

1. After logging in with `admin/admin`, you can change these credentials.

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- ntopng opens the capture as root, then runs as the image's own `ntopng` user.
  - That user's uid and gid come from the Debian package in the image and change between image builds (994:989 in early 2026, 999:995 at the current digest). After an image update, check that `ntopng/` on the host belongs to the new `docker exec ntopng id ntopng`, and chown it if not; otherwise ntopng can't write its data.

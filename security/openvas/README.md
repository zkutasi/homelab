# OpenVAS

A full-featured vulnerability scanner. Its capabilities include unauthenticated and authenticated testing, various high-level and low-level internet and industrial protocols, performance tuning for large-scale scans and a powerful internal programming language to implement any type of vulnerability test.

- [Official site](https://www.openvas.org/)
- [Source repository](https://github.com/greenbone/)
- [Documentation](https://www.greenbone.net/en/documents/)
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
    |openvas.port_http|all|M|The host port of the OpenVAS web UI over HTTP|
    |openvas.port_https|all|M|The host port of the OpenVAS web UI over HTTPS|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook security/openvas/central/deploy-openvas.yaml --no-check
    ```

### Post deployment

1. For some reason the DB is not initialized at all in this scenario. Initialize it with the following command for the `pg-gvm` container to come up properly:

    ```bash
    docker run --rm -it \
    --user root \
    --entrypoint /bin/bash \
    -v psql_data:/var/lib/postgresql \
    -v psql_socket:/var/run/postgresql \
    registry.community.greenbone.net/community/pg-gvm:stable \
        gosu postgres /usr/lib/postgresql/17/bin/initdb -D /var/lib/postgresql/17/main
    ```

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- Greenbone's registry has no version tags: the feed data images, nginx and gvm-config are untagged, the others use `stable`. Greenbone removes old digests within days, so none is pinned to a digest and Renovate doesn't track them. Every service always pulls, so every redeploy fetches the current images.
- The restart policies follow Greenbone's own compose file instead of the repository's `unless-stopped` rule: several services wait for the data containers to complete, which `unless-stopped` would break.
- `vulnerability-tests`, `notus-data`, `scap-data`, `cert-bund-data`, `dfn-cert-data`, `data-objects`, `report-formats`, `pg-gvm`, `pg-gvm-migrator`, `gvmd` and `gvm-config` have no healthcheck in their compose file, as their images define one
- `gsad` and `openvasd` have no healthcheck: their images have no HTTP client, only Perl and Python
- `openvas`, `gvm-tools` and `configure-openvas` have no healthcheck: the first only tails a log, the second is an idle shell, the third runs once

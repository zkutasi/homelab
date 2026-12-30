# LaraPaper

A self-hosted, community-maintained TRMNL server (BYOS) in Laravel. It serves screens to TRMNL and other e-paper devices, with playlists, Liquid templates, community recipes and local plugins.

- ~~Official site~~
- [Source repository](https://github.com/usetrmnl/larapaper)
- [Documentation](https://usetrmnl.github.io/larapaper/)
- [Image repo](https://github.com/usetrmnl/larapaper/pkgs/container/larapaper)
- ~~Other sites~~

## The setup

## Prerequisites

1. The k8s nodes have the transform runner's AppArmor profile loaded by [`kubernetes/configure-k8s-hosts.yaml`](../../../kubernetes/README.md#extra-settings); without it the runner pod doesn't start

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |larapaper.url|all|M|The full URL the app is reached on (e.g. `https://larapaper.example.home`), used for its links (`APP_URL`)|
    |larapaper.app_key|all|M|Laravel's encryption key (`APP_KEY`), `base64:` followed by 32 random bytes in base64, e.g. from `echo "base64:$(openssl rand -base64 32)"`. Changing it makes the secrets LaraPaper stored unreadable|
    |larapaper.transform_runner_api_key|all|M|The API key LaraPaper sends to its transform runner (`TRANSFORM_RUNNER_TOKEN`), which the runner requires (`TRANSFORM_API_KEY`), 32 letters and digits, e.g. from the generator in the root README's secrets section|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook dashboard/eink/larapaper/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

1. Register the first user on the UI; further registrations stay off (`MULTIUSER_REGISTRATION_ENABLED`)
2. Point each device at `http://` followed by the App's host name: on firmware 1.4.6 or later, choose "Custom Server" after the Wi-Fi setup
3. Turn on "Permit Auto-Join" in the header to add the devices as they connect, or add each one under Devices by its MAC address and API key

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- The HTTPProxy also serves plain HTTP (`permitInsecure: true`), as the devices don't trust the internal CA. `TRUSTED_PROXIES` is `*`, so LaraPaper builds its URLs with the scheme each request came in with.
- The first user and the devices are set up on the UI: LaraPaper has no API for them.
- Only the first user (database ID 1) sees the Auto-Join toggle and the Add Device dialog. IDs aren't reused, so once that account is deleted, no later account gets them.
- The pod runs as `www-data` (UID 82 in the Alpine-based image) with a writable root filesystem, as the image's s6, nginx and PHP-FPM write inside the container.
- The `database` volume holds the SQLite database; back it up before an upgrade.

### Transform runner

- Plugin transforms (Python, Node.js, PHP, Ruby) run in a second Deployment, the [BYOS Transform Runner](https://github.com/bnussbau/byos-transform-runner), not with the Node.js binary inside the LaraPaper container (`TRANSFORM_PROVIDER: http`).
- The runner sandboxes each transform with bubblewrap, which needs a user namespace. Ubuntu 24.04 restricts them (`kernel.apparmor_restrict_unprivileged_userns=1`), so the runner container uses the nodes' `unconfined-userns` AppArmor profile, which allows only that, plus an unconfined seccomp profile.
- The runner has no private `/proc` for its sandboxes, as Kubernetes keeps `/proc` masked; the transforms run without one, which the runner supports.
- A NetworkPolicy lets only the LaraPaper pod reach the runner, and the runner only the node-local DNS and public IPv4 addresses, so transforms can't reach the home network, the cluster or the metadata address.
- At most 4 transforms run at once (`TRANSFORM_MAX_CONCURRENCY`), each with up to 128 MB, within the runner's 1Gi memory limit.

# Pulse

Monitoring for Proxmox, Docker, Kubernetes, TrueNAS, and vSphere that watches your infrastructure for you: smart alerts, AI patrols that catch silent failures, and verified fixes

- [Official site](https://pulserelay.pro/)
- [Source repository](https://github.com/rcourtman/Pulse)
- [Documentation](https://github.com/rcourtman/Pulse/blob/main/docs/README.md)
- [Image repo](https://hub.docker.com/r/rcourtman/pulse)
- ~~Other sites~~

## The setup

Deploy the central component in the Kubernetes cluster and put down agents everywhere. Agents are single binaries.

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |pulse.admin_username|all|M|Pulse's admin user, set on every start (`PULSE_AUTH_USER`), so the bootstrap-token setup on the UI is skipped|
    |pulse.admin_password|all|M|The password of Pulse's admin user (`PULSE_AUTH_PASS`, plain text, which Pulse hashes). It is applied on every start, so a change takes effect on the next deploy. Pulse checks no strength here, unlike its UI, so use a strong one, e.g. 32 letters and digits from the generator in the root README's secrets section|
    |pulse.public_url|all|M|The URL the app is reached on (`PULSE_PUBLIC_URL`), used for the links in the UI and in notifications|

### Deploy the central component

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/allinone/pulse/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment of the central component

### Deploy the unified agents

Agents are deployable from the UI, as it provides a very comprehensive step-by-step tutorial with many alternatives.

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- For temperature monitoring, one needs to install `lm-sensors` package and set it up. V5 and onwards does not need the `sensor-proxy` component anymore.
- The admin user comes from `pulse.admin_username` and `pulse.admin_password` on every start, so there is no bootstrap token to take from the logs. Pulse's UI refuses weak passwords (it wants lower and uppercase characters, numbers and a special character), but the preset one isn't checked
- Discovery is turned on and scans `network.subnet`
- The `--insecure` option might be needed to avoid certificate validation issues while installing the Agents. Also use the `-k` switch for the CURL command to avoid this.
- For some reason, I get 100% CPU on both on my cluster (Pulse using like 5-6 CPU) and in my Browser when adding a bunch of Agents. Actually debugging the issue seems to be very hard on itself.

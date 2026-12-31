# Kener

Stunning status pages, batteries included!

- [Official site](https://kener.ing/)
- [Source repository](https://github.com/rajnandan1/kener)
- [Documentation](https://kener.ing/docs)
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
    |kener.admin_email|all|M|The email of the admin user that `configure-kener.yaml` creates on a fresh install, also the playbooks' login|
    |kener.admin_name|all|O|The display name of that admin user. Defaults to `Admin`|
    |kener.admin_password|all|M|The password of that admin user, 32 letters and digits, e.g. from the generator in the root README's secrets section. Kener wants at least one digit, one lowercase and one uppercase letter in it|
    |kener.redis_password|all|M|A random password for the bundled Redis instance, 12 letters and digits, e.g. from the generator in the root README's secrets section|
    |kener.secret_key|all|M|A random secret, 64 letters and digits, e.g. from the generator in the root README's secrets section|
    |kener.url|all|M|The full URL the app is reached on (e.g. `https://kener.example.home`)|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/uptime/kener/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

3. Create the admin user on a fresh install

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/uptime/kener/central/configure-kener.yaml --no-check
    ```

### Post deployment

1. Create the monitors from the inventory's `exposed_services`, its hosts and the cluster's HTTPProxies; run it again after those change

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/uptime/kener/central/configure-kener-monitors.yaml --no-check
    ```

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- The playbooks use the API of Kener's own UI (`/manage/api`, with the session cookie of the admin login). Kener 4.0.17's public v4 API needs an API key made on the UI, and can't delete monitors.
- Monitors aren't added on the UI: `configure-kener-monitors.yaml` removes every monitor it doesn't create, Kener's sample ones included.
- The monitors:
  - an HTTPS one for each of a host's `exposed_services` with an HTTP port, plus an HTTP one where `insecure_also` is set;
  - a TCP one for each `backend_port.tcp` port, and an SSH one, a TCP check of the SSH port, for each host outside the `windows` group;
  - a ping for each host;
  - an HTTPS one for each HTTPProxy in the cluster.
- UDP ports get no monitor, as Kener has no UDP monitor.
- The cluster's monitors (category `k8s`) are on a page of their own, `/k8s`, and the hosts' monitors on the home page: Kener loads a page's monitors in one request of at most 100, so a page with more shows none. `configure-kener-monitors.yaml` stops before a page would get more than 100.
- The container gets `NET_RAW` and may escalate privileges, as Kener's `ping` gets its raw socket from a file capability; without them the ping monitors fall back to a DNS lookup and stay up whether the host answers or not.
- The HTTPS monitors accept certificates Kener can't verify (`allowSelfSignedCert`), as it doesn't trust the internal CA.

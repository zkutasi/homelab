# Checkmate

An open-source, self-hosted tool designed to track and monitor server hardware, uptime, response times, and incidents in real-time with beautiful visualizations.

- [Official site](https://checkmate.so/)
- [Source repository](https://github.com/bluewave-labs/checkmate)
- [Documentation](https://checkmate.so/docs)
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
    |checkmate.admin_email|all|M|The email of the admin user that `configure-checkmate.yaml` creates on a fresh install, also the playbooks' login|
    |checkmate.admin_first_name|all|O|The first name of that admin user, letters, spaces, hyphens and periods only. Defaults to `Admin`|
    |checkmate.admin_last_name|all|O|The last name of that admin user, letters, spaces, hyphens and periods only. Defaults to `User`|
    |checkmate.admin_password|all|M|The password of that admin user, 32 letters and digits, e.g. from the generator in the root README's secrets section, followed by a `-`. Checkmate wants at least one digit, one lowercase and one uppercase letter and one special character in it|
    |checkmate.jwt_secret|all|M|A random secret, 64 letters and digits, e.g. from the generator in the root README's secrets section|
    |checkmate.url|all|M|The full URL the app is reached on (e.g. `https://checkmate.example.home`)|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/uptime/checkmate/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

3. Create the admin user on a fresh install

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/uptime/checkmate/central/configure-checkmate.yaml --no-check
    ```

### Post deployment

1. Create the monitors from the inventory's `exposed_services`, its hosts and the cluster's HTTPProxies; run it again after those change

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/uptime/checkmate/central/configure-checkmate-monitors.yaml --no-check
    ```

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- Swagger API docs are available at `/api-docs`.
- Infrastructure as code is not possible, but the API is there to automate: the playbooks use it, with the JWT of the admin login.
- Monitors aren't added on the UI: `configure-checkmate-monitors.yaml` removes every monitor it doesn't create.
- The monitors, each in the group of its host (`k8s` for the cluster's nodes and HTTPProxies):
  - an HTTPS one for each of a host's `exposed_services` with an HTTP port, plus an HTTP one where `insecure_also` is set;
  - a port one for each `backend_port.tcp` port, and an SSH one, a check of the SSH port, for each host outside the `windows` group;
  - a ping for each host;
  - an HTTPS one for each HTTPProxy in the cluster.
- Services with `accepted_extra_statuscodes` show as down, as Checkmate takes only a 2xx status as up. UDP ports get no monitor, as Checkmate has no UDP monitor.
- The container gets `NET_RAW`, as Checkmate's `ping` gets its raw socket from a file capability; without it the ping monitors fail to start `ping`.
- The HTTPS monitors verify the certificates: Checkmate trusts the internal CA (`NODE_EXTRA_CA_CERTS`).
- Bulk import seems possible, though the button is missing from the UI for me.
- No API keys are possible, only username/password auth on the API.
- For each monitor, the settings are not as diverse as the other contenders: only the response JSON can be matched against a regex, but not the status code for example.

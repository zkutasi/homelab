# Fail2Ban

Daemon to ban hosts that cause multiple authentication errors

- ~~Official site~~
- [Source repository](https://github.com/fail2ban/fail2ban)
- [Documentation](https://github.com/fail2ban/fail2ban/wiki)
- ~~Image repo~~
- ~~Other sites~~

## The setup

I have deployed a full stack of some tools to help me visualize the banned IPs:

- [GeoIP Updater](https://github.com/maxmind/geoipupdate) - A Tool to periodically download the latest GeoIP database from [MaxMind](https://www.maxmind.com/)
- Fail2Ban itself
- [Fail2Ban GeoExporter](https://github.com/vdcloudcraft/fail2ban-geo-exporter) - Prometheus exporter for IP GeoLocations
- [Fail2Ban Exporter](https://github.com/hctrdev/fail2ban-prometheus-exporter) - A regular exporter for basic metrics

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |port_fail2ban_exporter|all|M|The host port of the Fail2ban exporter metrics endpoint|
    |port_fail2ban_geoexporter|all|M|The host port of the Fail2ban geo exporter metrics endpoint|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook security/fail2ban/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook security/fail2ban/deploy-fail2ban.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. Deploy the Prometheus configs locally

    ```bash
    ./deploy-k8s.sh
    ```

2. Load in any of the matching Grafana dashboards

    - [19691](https://grafana.com/grafana/dashboards/19691-fail2ban-banned-locations/)

## Commands

## Notable comments

- There is a neat little Grafana dashboard and a full stack for exposing the GeoLocation of the banned IPs, see [this reddit post](https://www.reddit.com/r/selfhosted/comments/1j9w4f6/feels_good_to_know_homelab_is_one_step_safer/) for inspiration.
- The `mode=aggressive` SSH jail might interfere with monitoring solutions, that open connections but stop at the pre-auth phase (Termix is one). Either consider switching back to the normal mode or switch off such behavior, else you will be banned a lot of times.
- `geoipupdate`, `fail2ban` and `f2b-exporter` have no healthcheck in their compose file, as their images define one
- Both exporters start only once fail2ban is healthy, as they read its socket and database. `f2b-geoexporter` also waits for `geoipupdate` to finish: it mounts the single database file, which Docker would otherwise create as a folder on a first deploy. A MaxMind outage during a redeploy therefore keeps `f2b-geoexporter` down until the next deploy.

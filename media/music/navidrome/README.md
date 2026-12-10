# Navidrome

An open source web-based music collection server and streamer. It gives you freedom to listen to your music collection from any browser or mobile device. It's like your personal Spotify!

- [Official site](https://www.navidrome.org/)
- [Source repository](https://github.com/navidrome/navidrome/)
- [Documentation](https://www.navidrome.org/docs/)
- [Image repo](https://hub.docker.com/r/deluan/navidrome)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |navidrome.port|all|M|The host port of the Navidrome web UI, also serving its metrics|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook media/music/navidrome/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook media/music/navidrome/deploy-navidrome.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. Deploy the Prometheus configs locally

    ```bash
    ./deploy-k8s.sh
    ```

2. Load in any of the matching Grafana dashboards

    - [18038](https://grafana.com/grafana/dashboards/18038-navidrome/)
    - [24397](https://grafana.com/grafana/dashboards/24397-navidrome-observability/)

## Commands

## Notable comments

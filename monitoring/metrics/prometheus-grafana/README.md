# kube-prometheus-stack

Use Prometheus to monitor Kubernetes and applications running on Kubernetes

- [Official site](https://prometheus.io)
- [Source repository](https://github.com/prometheus-operator/kube-prometheus)
- [Documentation](https://prometheus.io/docs/introduction/overview/)
- [Helm Chart](https://github.com/prometheus-community/helm-charts/tree/main/charts/kube-prometheus-stack)
- ~~Image repo~~
- ~~Other sites~~

Grafana - Grafana Open Source Software (OSS) enables you to query, visualize, alert on, and explore your metrics, logs, and traces wherever they’re stored. Grafana data source plugins enable you to query data sources including time series databases like Prometheus and CloudWatch, logging tools like Loki and Elasticsearch, NoSQL/SQL databases like Postgres, CI/CD tooling like GitHub, and many more. Grafana OSS provides you with tools to display that data on live dashboards with insightful graphs and visualizations.

- [Official site](https://grafana.com/oss/grafana/)
- [Source repository](https://github.com/prometheus-operator/kube-prometheus)
- [Documentation](https://grafana.com/docs/grafana/latest/)
- [Helm Chart](https://github.com/prometheus-community/helm-charts/tree/main/charts/kube-prometheus-stack)
- ~~Image repo~~
- Other sites:
  - [Dashboards](https://grafana.com/grafana/dashboards/)

## The setup

The used helm chart is the `kube-prometheus-stack`, which installs the following components:

- Grafana provides the visuals, querying Prometheus, Loki and anything other required
- Prometheus collects all the metrics
- Alertmanager provides metrics-based alerting
- Kube-state-metrics provides Kubernetes level metrics
- Node exporter provides Host level metrics --- With Alloy, this is no longer required though

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |grafana.admin_user|all|M|The Grafana admin username|
    |grafana.admin_password|all|M|The Grafana admin password|
    |grafana.hostname|all|O|The full URL Grafana is reached on (e.g. `https://grafana.example.home`)|
    |grafana.dashboards|all|O|A list of the Grafana dashboards to save into the repo and load back into Grafana. If not set, no dashboards are saved or loaded|
    |grafana.dashboards.uid||M|The UID of the dashboard, see the dashboard URL|
    |grafana.dashboards.save_name||M|The file name to save it as, without the .json extension|
    |influxdb.admin_token|all|M|A random API token for the admin user, 64 letters and digits, e.g. from the generator in the root README's secrets section|
    |influxdb.hostname|all|M|The hostname InfluxDB is reachable on|
    |influxdb.port|all|M|The port InfluxDB is reached on (e.g. 443 behind the reverse proxy)|
    |prometheus.url|all|M|The URL Prometheus is reached on, without a trailing slash|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/metrics/prometheus-grafana/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. The Prometheus configs are deployed together with the app by `./deploy-k8s.sh`

## Commands

## Notable comments

- For a very cool CLI-based tool for Grafana, check out [GDG (Grafana Dash-n-Grab)](https://github.com/esnet/gdg)
- For saving Grafana dashboards into the git repo, one can use the `save-grafana-dashboards.yaml` Ansible playbook. It uses the optional `grafana.dashboards` structure in the `all` group vars (if not set, nothing is saved): each array element has a field `uid` (get it by looking at the dashboard URL) and `save_name` (without the .json extension). It leaves out Grafana's internal `id` and `version`, and turns the `\r\n` line breaks of queries edited on Windows into `\n`, so a save only shows real changes.
- For loading the saved dashboards back into Grafana, one can use the `load-grafana-dashboards.yaml` Ansible playbook. It uses the same `grafana.dashboards` structure, and only loads the dashboards whose file differs from the live dashboard (ignoring `id` and `version`).
- The InfluxDB data source (Flux, the `proxmox` bucket of the organization named after `network.domain`) comes from a labelled Secret in `extra-manifests`, not from `grafana.additionalDataSources`: its token is secret, and a list in the private values would replace the Loki entry of `app-values.yaml` instead of adding to it. `generate-configuration.yaml` creates the token through InfluxDB's API, allowed only to read that bucket, or reuses the one it created before, so InfluxDB has to run first.

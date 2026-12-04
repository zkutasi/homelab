# Metrics

Collecting, storing and alerting on metrics from the hosts, containers and Apps.

## Requirements

- Free and Open source, preferably 0$ cost

## Contenders

- [cAdvisor](https://github.com/google/cadvisor) - Resource usage and performance of running containers
- [InfluxDB](https://www.influxdata.com/) - Datastore for metrics, events and real-time analytics
- Prometheus exporters - Exporters bringing hosts and Apps into Prometheus
- [kube-prometheus-stack](https://prometheus.io) - Prometheus, Alertmanager and Grafana on Kubernetes
- [Silence-operator](https://github.com/giantswarm/silence-operator) - Manages Alertmanager silences as custom resources
- Textfile collectors - Scripts that feed host, service and container state into node-exporter's textfile directory

## Usage

### Ansible inventory setup

Variables that are shared more widely than this group of Apps are not listed here, but in the more generic README files higher up in the folder structure. Only the variables shared by the Apps of this group are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |node_exporter_textfiles_dir|host|M|The directory where node-exporter reads the textfiles from|

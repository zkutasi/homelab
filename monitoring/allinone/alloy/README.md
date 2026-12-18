# Alloy

Grafana Alloy combines the strengths of the leading collectors into one place. Whether observing applications, infrastructure, or both, Grafana Alloy can collect, process, and export telemetry signals to scale and future-proof your observability approach.

- [Official site](https://grafana.com/oss/alloy-opentelemetry-collector/)
- [Source repository](https://github.com/grafana/alloy)
- [Documentation](https://grafana.com/docs/alloy/latest/)
- Image repo:
  - [Docker image](https://hub.docker.com/r/grafana/alloy)
  - [Helm chart](https://github.com/grafana/alloy/tree/main/operations/helm/charts/alloy)
- ~~Other sites~~

## The setup

Alloy is deployed everywhere, on the Kubernetes cluster as well as on standalone hosts. It collects logs and forward them to Loki and metrics are forwarded to Prometheus. Then Grafana has access to both.

Also Alloy bundles Beyla, for no-code instrumentation eBPF application observability.

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |alloy.beyla_enabled|all|O|Whether to enable Beyla's eBPF collector. Default is False|
    |alloy.beyla_geoip_enabled|all|O|Whether to enable Beyla's GeoIP features. Default is False|
    |alloy.port|all|M|The host port of the Alloy web UI and API|
    |alloy.monitor_containers|host|O|Whether to monitor docker containers or not. Default is True|
    |loki.url|all|M|The URL Loki is reached on, without a trailing slash. Alloy on the Docker hosts pushes its logs there|
    |prometheus.url|all|M|The URL Prometheus is reached on, without a trailing slash. Alloy on the Docker hosts remote-writes its metrics there|

### Deploy the kubernetes deployment

1. Generate configuration from the Ansible inventory: the HTTPProxy, the certificate, and the ScrapeConfig with which Prometheus scrapes the host agents (on the `docker` hosts except `external`, and on the `proxmox` hosts)

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/allinone/alloy/k8s/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Deploy the host agents on docker hosts

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/allinone/alloy/docker/deploy-alloy.yaml --no-check
    ```

### Deploy the host agents on baremetal hosts

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/allinone/alloy/host/deploy-alloy.yaml --no-check
    ```

2. Configure Alloy and (re)start its service. It also makes Alloy listen on all addresses on `alloy.port`, so Prometheus can scrape it. Re-run it whenever the Alloy configuration changes.

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/allinone/alloy/host/configure-alloy.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. Prometheus scrapes every Alloy's own metrics as job `alloy`: the Kubernetes Pods through the chart's ServiceMonitor, the host agents through the generated ScrapeConfig (with a `host` label)
2. The alert rules in `k8s/extra-manifests/prometheusrule-alloy.yaml` are deployed with the Kubernetes deployment

    - An Alloy that can't be scraped, has unhealthy or slow components, or failed to load its configuration
    - Log lines dropped on the way to Loki, or samples that failed to be written to Prometheus

## Commands

## Notable comments

- Beyla in Alloy seems to be lacking some features, and is generally not on par to the separate Beyla instance, but requires much less configuration (albeit the config is Alloy-esque). It could provide a little better footprint and more unified pipelines.
- On Kubernetes, each Alloy Pod only tails the Pods of its own node (the `spec.nodeName` selector in `discovery.kubernetes "pod"`, where `HOSTNAME` is the node name), so every log line is sent once; without it, every Alloy Pod sends every line, and Loki rejects the late copies as too old
- On Kubernetes, Alloy keeps its data (the log read positions) in `/var/lib/alloy` on the node (a hostPath), so a restarted Pod continues where it stopped instead of re-sending all container logs and the whole syslog
- Alloy collects no host metrics (`node_*`): they come from the separate node-exporter only, so they aren't collected twice. Moving the host metrics into Alloy means removing node-exporter in the same change.
- With `alloy.beyla_geoip_enabled`, Alloy doesn't wait for `geoipupdate`: a MaxMind outage must not keep the agent down. Beyla has no geo data until the download lands; it mounts the database folder, so a missing file breaks nothing.

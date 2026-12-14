# External DNS

Configure external DNS servers dynamically from Kubernetes resources

- [Official site](https://kubernetes-sigs.github.io/external-dns/latest/)
- [Source repository](https://github.com/kubernetes-sigs/external-dns)
- [Documentation](https://kubernetes-sigs.github.io/external-dns/latest/)
- [Helm Chart](https://github.com/kubernetes-sigs/external-dns/tree/master/charts/external-dns)
- ~~Image repo~~
- ~~Other sites~~

## The setup

Whenever there is a HTTPProxy Contour ingress is deployed, the system checks which FQDN-IP mapping has to be shipped into the DNS Server and when applicable, does it. There is a Pi-hole configured in there as local DNS Server.

## Prerequisites

- Ingress (Contour) installed
- Local DNS Server (Pi-hole) is installed

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook kubernetes/infrastructure/external-access/external-dns/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. The Prometheus configs are deployed together with the app by `./deploy-k8s.sh`

2. Load in any of the matching Grafana dashboards

    - [15038](https://grafana.com/grafana/dashboards/15038-external-dns/)
    - [23969](https://grafana.com/grafana/dashboards/23969-external-dns/)

## Commands

## Notable comments

- The Pi-hole password reaches external-dns through the `external-dns-pihole` Secret, which `generate-configuration.yaml` writes into `extra-manifests/`, as the `EXTERNAL_DNS_PIHOLE_PASSWORD` env, not as a command line argument. A pod reads it only when it starts: after changing the password, regenerate, redeploy, then `kubectl -n external-dns rollout restart deployment external-dns`
- external-dns owns the Pi-hole records under `kubernetes.internal_domain` (`policy: sync` with a domain filter on that domain):
  - it adds the records of new Services and HTTPProxies and deletes the ones whose Service or HTTPProxy is gone, with one Pi-hole config change per record
  - it leaves the local DNS entries outside that domain alone; Pi-hole's `configure-pihole.yaml` owns those
  - a record added by hand under that domain is deleted at the next sync

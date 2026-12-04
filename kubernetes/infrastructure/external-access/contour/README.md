# Contour

Contour is a Kubernetes ingress controller using Envoy proxy.

- [Official site](https://projectcontour.io/)
- [Source repository](https://github.com/projectcontour/contour)
- [Documentation](https://projectcontour.io/docs/)
- [Helm Chart](https://github.com/projectcontour/helm-charts/tree/main/charts/contour)
- ~~Image repo~~
- ~~Other sites~~

## The setup

The chosen ingress controller. Will provide access to HTTP endpoints.

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|

### Deploy the app

1. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. The Prometheus configs are deployed together with the app by `./deploy-k8s.sh`

2. Load in any of the matching Grafana dashboards

    - [21396](https://grafana.com/grafana/dashboards/21396-contour-ingress-metrics/)
    - [21402](https://grafana.com/grafana/dashboards/21402-contour-global-metrics/).
    - [23239](https://grafana.com/grafana/dashboards/23239-envoy-proxy-monitoring/)

## Commands

To test if MetalLB and Contour works, you can use this small test

```bash
kubectl apply -f https://projectcontour.io/examples/kuard-httpproxy.yaml
kubectl get po,svc,httpproxy -l app=kuard
```

Remove afterwards:

```bash
kubectl delete httpproxies.projectcontour.io kuard
kubectl delete service kuard
kubectl delete deployments.apps kuard
```

## Notable comments

- Contour & Envoy certs are valid only for a year! Contour expects upgrades once a year at least as the certs are regenerated in each helm upgrade.

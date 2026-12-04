# Cert-manager

Automatically provision and manage TLS certificates in Kubernetes

- [Official site](https://cert-manager.io/)
- [Source repository](https://github.com/cert-manager/cert-manager)
- [Documentation](https://cert-manager.io/docs/)
- ~~Image repo~~
- ~~Other sites~~

## The setup

Cert-manager will provide the self-signed certificates from a self-signed rootCA as well as later on a LetsEncrypt-based external access system.

## Prerequisites

1. The internal CA must exist in `security/certificates/certs/` (`ca.crt` and `ca.key`). It is normally already there, with `ca.key` decrypted from its SOPS-encrypted copy. Only on a brand new setup generate it once:

    ```bash
    cd "$(git rev-parse --show-toplevel)"/security/certificates/
    ./internal-certs.sh
    ```

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|

### Deploy the app

1. Generate configuration (the internal CA secret)

    ```bash
    ./common-ansible-run-playbook.sh --playbook kubernetes/infrastructure/external-access/cert-manager/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

1. Load the CA (`security/certificates/certs/ca.crt`) into the Browser as trusted CA

## Metrics, Alerts, Notifications

1. Load in any of the matching Grafana dashboards

    - [22184](https://grafana.com/grafana/dashboards/22184-cert-manager2/)
    - [20842](https://grafana.com/grafana/dashboards/20842-cert-manager-kubernetes/)
    - [20340](https://grafana.com/grafana/dashboards/20340-cert-manager/)

2. The alert rules in `extra-manifests/prometheusrule-cert-manager.yaml` are deployed with the App

    - cert-manager down, a Certificate, Issuer or ClusterIssuer not ready
    - A certificate not renewed a day after its renewal time, or expiring within 7 days
        - The renewal time follows each Certificate's own `renewBefore`, so no fixed expiry threshold is needed
    - ACME server errors (5xx) or rate limits (429)

## Commands

## Notable comments

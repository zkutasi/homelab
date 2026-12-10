# SeaweedFS

SeaweedFS is a distributed storage system for object storage (S3), file systems, and Iceberg tables, designed to handle billions of files with O(1) disk access and effortless horizontal scaling.

- [Official site](https://seaweedfs.com/)
- [Source repository](https://github.com/seaweedfs/seaweedfs)
- [Documentation](https://seaweedfs.com/docs/deploy/)
- [Image repo](https://hub.docker.com/r/chrislusf/seaweedfs)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |seaweedfs.admin_access_key|all|M|The S3 access key of the admin user|
    |seaweedfs.admin_secret_key|all|M|The S3 secret key of the admin user|
    |seaweedfs.read_access_key|all|M|The S3 access key of the read-only user|
    |seaweedfs.read_secret_key|all|M|The S3 secret key of the read-only user|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook storage/s3/seaweedfs/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. The [matching Grafana dashboard](https://github.com/seaweedfs/seaweedfs/blob/master/k8s/charts/seaweedfs/dashboards/seaweedfs-grafana-dashboard.json) will be auto-provisioned.
2. The alert rules in `extra-manifests/prometheusrule-seaweedfs.yaml` are deployed with the App

    - SeaweedFS down, its volume slots running out, read-only volumes, failing writes or uploads, and S3 server errors
    - Free disk space is watched by the chart's `KubePersistentVolumeFillingUp` on the data PVC

## Commands

## Notable comments

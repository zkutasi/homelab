# Rook

Storage Orchestration for Kubernetes

- [Official site](https://rook.io/)
- [Source repository](https://github.com/rook/rook)
- [Documentation](https://rook.io/docs/rook/latest-release)
- Helm Chart:
  - [Operator](https://github.com/rook/rook/tree/master/deploy/charts/rook-ceph)
  - [Cluster](https://github.com/rook/rook/tree/master/deploy/charts/rook-ceph-cluster)
- ~~Image repo~~
- ~~Other sites~~

## The setup

Rook can provide the following:

- Block Storage
- Filesystem storage
- Object Storage

## Prerequisites

- Kubernetes Nodes shall have disks useful for storage.
- Rook Operator is deployed

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|

### Deploy the Operator

1. Install with the provided script, from the `operator` folder

    ```bash
    ./deploy-k8s.sh
    ```

### Deploy Rook

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook kubernetes/infrastructure/storage/rook/generate-configuration.yaml --no-check
    ```

2. Install with the provided script, from the App's own folder

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

1. Create a dashboard user via the toolbox Pod

    ```bash
    echo "<PASSWORD>" | kubectl -n rook-ceph exec -ti deployments/rook-ceph-tools -- ceph dashboard ac-user-create <USERNAME> -i /dev/stdin administrator
    ```

## Metrics, Alerts, Notifications

1. Some PrometheusAlerts are delivered by the chart itself

2. Load in any of the matching Grafana dashboards

    - [2842](https://grafana.com/grafana/dashboards/2842-ceph-cluster/)

## Commands

### Uninstall Rook

There is deliberately no `undeploy-k8s.sh`: tearing down Ceph destroys all data on its disks, so it's manual only. To uninstall Rook, follow these steps

1. Uninstall the cluster

    ```bash
    helm --namespace rook-ceph uninstall rook-ceph-cluster
    ```

2. Ensure Helm resources are deleted

    ```bash
    kubectl --namespace rook-ceph delete cephobjectstore ceph-objectstore &
    kubectl --namespace rook-ceph delete cephfilesystem ceph-filesystem &
    kubectl --namespace rook-ceph delete cephblockpool ceph-blockpool &
    kubectl --namespace rook-ceph delete cephcluster rook-ceph &
    ```

3. Remove finalizers from resources

    ```bash
    kubectl --namespace rook-ceph get cephblockpools.ceph.rook.io ceph-blockpool -o json | jq '.metadata.finalizers = null' | kubectl apply -f -
    kubectl --namespace rook-ceph get cephfilesystems.ceph.rook.io ceph-filesystem -o json | jq '.metadata.finalizers = null' | kubectl apply -f -
    kubectl --namespace rook-ceph get cephobjectstores.ceph.rook.io ceph-objectstore -o json | jq '.metadata.finalizers = null' | kubectl apply -f -
    kubectl --namespace rook-ceph get cephcluster.ceph.rook.io rook-ceph -o json | jq '.metadata.finalizers = null' | kubectl apply -f -
    ```

4. Uninstall the Operator

    ```bash
    helm --namespace rook-ceph uninstall rook-ceph
    ```

5. Delete the namespace

    ```bash
    kubectl delete namespace rook-ceph
    ```

6. Remove local data from disk

    ```bash
    ansible all -i kubernetes/k8s-install/kubespray/inventory/hosts.yaml --become -a 'rm -rvf /var/lib/rook'
    ```

7. ZAP the disk to wipe it clean

    ```bash
    ansible kube_node -i kubernetes/k8s-install/kubespray/inventory/hosts.yaml --become -a 'sgdisk --zap-all /dev/sdb'
    ansible kube_node -i kubernetes/k8s-install/kubespray/inventory/hosts.yaml --become -a 'blkdiscard /dev/sdb'
    ansible kube_node -i kubernetes/k8s-install/kubespray/inventory/hosts.yaml --become -a 'partprobe /dev/sdb'
    ```

## Notable comments

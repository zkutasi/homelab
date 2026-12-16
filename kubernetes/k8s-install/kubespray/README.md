# Kubespray

Deploy a Production Ready Kubernetes Cluster

- [Official site](https://kubespray.io)
- [Source repository](https://github.com/kubernetes-sigs/kubespray)
- [Documentation](https://kubespray.io)
- ~~Image repo~~
- ~~Other sites~~

## The setup

Opted for a 3master + 3worker setup, virtualized under Proxmox. This gives me HA to play with too. Initially I wanted to save resources and go with 3 Nodes only sharing master/worker roles, but figured it would make more sense to keep things separate as I would learn more.

## Prerequisites

- A few VMs or Hosts for Nodes
- Ansible installed

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

Kubespray requires an inventory to identify what to do with the Nodes, which roles they are intended to be running. The inventory is best to be created from the sample inventory from the git repo (see later).

### Install

1. First clone the kubespray git repo

    `git clone https://github.com/kubernetes-sigs/kubespray.git kubespray-repo`

2. Copy the inventory as it contains all the settings too

    `cp -R kubespray-repo/inventory/sample inventory`

3. Edit the inventory file itself... I used a YAML format instead of INI
   1. Also edit the settings if needed. These are my changes:

    | File | Setting | Comment |
    |------|---------|---------|
    |group_vars/all/all.yml|ntp_enabled: true||
    |group_vars/all/all.yml|upstream_dns_servers: ...|The Pi-holes, so CoreDNS and NodeLocalDNS forward every other name to them directly, not to the nodes' own resolver list|
    |group_vars/etcd.yml|etcd_metrics_port: 2381|Enable ETCD metrics|
    |group_vars/k8s_cluster/addons.yml|helm_enabled: true||
    |group_vars/k8s_cluster/addons.yml|metrics_server_enabled: true||
    |group_vars/k8s_cluster/k8s-cluster.yml|kube_proxy_strict_arp: true||
    |group_vars/k8s_cluster/k8s-cluster.yml|kube_encrypt_secret_data: true||
    |group_vars/k8s_cluster/k8s-cluster.yml|kubernetes_audit: true||
    |group_vars/k8s_cluster/k8s-cluster.yml|kubeconfig_localhost: true||
    |group_vars/k8s_cluster/k8s-cluster.yml|auto_renew_certificates: true||
    |group_vars/k8s_cluster/k8s-cluster.yml|coredns_external_zones: ...|Set up the private DNS servers for the `home` network domain|
    |group_vars/k8s_cluster/k8s-cluster.yml|nodelocaldns_external_zones: ...|Set up the private DNS servers for the `home` network domain|
    |group_vars/k8s_cluster/k8s-cluster.yml|searchdomains: ...|At least one searchdomain is required if removing the defaults|
    |group_vars/k8s_cluster/k8s-cluster.yml|remove_default_searchdomains: true|Do not add default.svc.cluster.local & svc.cluster.local as search domains|
    |group_vars/k8s_cluster/k8s-net-calico.yml|typha_enabled: true|For Whisker this is required|
    |group_vars/k8s_cluster/k8s-net-calico.yml|typha_secure: true|For Whisker this is required|
    |group_vars/k8s_cluster/k8s-net-calico.yml|typha_replicas: 1||
    |group_vars/k8s_cluster/k8s-net-calico.yml|calico_node_extra_envs: ...|Enable Flow logs generation towards Goldmane|
    |group_vars/k8s_cluster/k8s-cluster.yml|kube_proxy_metrics_bind_address: 0.0.0.0:10249|Required for Prometheus to be able to scrape these addresses|

4. Run the ping-check to see if the inventory data is correct

    `./run-ping.sh`

5. Run the installer

    `./run-install.sh`

    `run-install.sh` and `run-upgrade.sh` pass every option but `--help` on to `common-ansible-run-playbook.sh`, so `--quiet` shows only changes, failures and the recaps, and `--limit` runs on some hosts only. `run-ping.sh --quiet` prints one line per host.

### Upgrade

You upgrade via checking out a new version of Kubespray first. So lets say, you installed via kubespray 2.29.0. Then you check out the N+1 version first (2.30.0), and upgrade, then the next one. Never jump between versions, it is not supported. Also jump only one Kubernetes major version at a time.

1. Check your version you installed with

    `git describe`

2. Checkout the next version

    `git tag`
    `git checkout <VERSION>`

3. Set `KUBE_VERSION` in `run-upgrade.sh` to the Kubernetes version to upgrade to, one minor version at a time. It has to be listed in `kubespray-repo/roles/kubespray_defaults/vars/main/checksums.yml`; the script stops otherwise. Kubespray can be stepped forward while keeping the current Kubernetes version. Move the execution environment's `ansible-core` pin first if the new release needs another one.

4. Run the upgrade with

    `./run-upgrade.sh`

5. Repeat if necessary

## Commands

- Special tags can be used to run a subset of activities only. Pass `--extra-args "--tags <TAGS>"` to `run-install.sh`, which hands it on to the playbook wrapper
  - `coredns,nodelocaldns` - If modifying CoreDNS/NodeLocalDNS
  - `download,calico` - If modifying Calico settings
  - `resolvconf` - If modifying /etc/resolv.conf in any way

- To enable a feature-gate, follow [this Wikipage](https://oneuptime.com/blog/post/2026-02-09-kubernetes-feature-gates-api-kubelet/view). For example for API Server:
  - First, query the available feature-gates: `kubectl -n kube-system exec -ti kube-apiserver-k8s-controller-1 -- kube-apiserver -h | grep -A 50 "feature-gates"`
  - Edit the file `/etc/kubernetes/manifests/kube-apiserver.yaml` and add the `--feature-gates` flag with the feature you want
  - The system will redeploy the new API Servers automatically

## Notable comments

- Unfortunately Kubespray is very conservative with Ansible versions... a too new one is just as bad as an old one. Make sure that you have the exact same version. A Navigator build is best to handle this, pinning the Ansible-core version.
- Make sure to also jump only 1 major version of Kubernetes at once, to avoid a failed upgrade.
- Make sure there is no PodDisruptionBudget blocking the Node draining, otherwise it won't get done.
- Renovate doesn't track Kubespray or its Kubernetes version: upgrades go one release at a time, need the matching `ansible-core` and a Kubernetes version the release supports, while Renovate would propose the newest release directly.

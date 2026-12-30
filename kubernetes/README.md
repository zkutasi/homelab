# Kubernetes

[Kubernetes](https://kubernetes.io/) is a container orchestration and management solution with a huge learning curve and vast potentials. I have chosen to run K8s because I work with it daily and it helps me keep sharp with technology and improve my knowledge with the vast landscape of Cloud Native applications.

Here is a matrix that collects most of the possibilities and their capabilities: [Kubernetes Distributions & Installers Matrix Table](https://nubenetes.com/matrix-table/#).

## Requirements

- Free and Open source, preferably 0$ cost
- A cluster installer capable of doing everything and so therefore highly configurable
- Native Kubernetes, no "playground"

## Contenders

### Installation

- [Kubeadm](https://kubernetes.io/docs/reference/setup-tools/kubeadm/) - The Original tool to install a Kubernetes cluster. Lots of cons though: It is a bit dated, but still widely used as it provides a low level understanding of what is going on. Heavy on the learning curve. Troubleshooting is a pain. Not supporting any tools, like monitoring, etc... to be installed.
- [Kops](https://kops.sigs.k8s.io/)
- [Kubespray](https://github.com/kubernetes-sigs/kubespray) - Deploy a Production Ready Kubernetes Cluster
- [Minikube](https://minikube.sigs.k8s.io/docs/) - A Simple way to test Kubernetes and gain knowledge. But not a native Kubernetes cluster, things work differently: No HA, no ingress, etc...
- [Kind](https://kind.sigs.k8s.io/) - Intended for development and testing. Not a native Kubernetes cluster, things work differently
- [K0s](https://k0sproject.io/)
- [K3s](https://k3s.io/)
- [Rancher RKE2](https://docs.rke2.io/) - From SUSE. The successor of RKE, which reached its end of life in 2025.
- [MicroK8s](https://microk8s.io/) - The Kubernetes flavor from Ubuntu.

### App sources

I would like to keep everything through Helm, so I could manage the lifecycle with helm commands.

So the sources to consider in preference order:

1. Official Helm Charts (bigger projects all should have them)
    - [Bitnami](https://github.com/bitnami/charts/tree/main) - **WARNING**: Bitnami recently stopped providing free updates for their portfolio's images
    - [CloudPirates](https://github.com/CloudPirates-io/helm-charts)
2. Take a library chart and just configure to use a specific image and version, with parameters to set up the app (env vars, mounts, dependencies, etc...)
    - [TrueCharts](https://trueforge.org/) - A community driven project with a vast array of Charts. Not preferred because it is not official, but they update pretty regularly. They even have a library chart to create new Charts, with only a `values.yaml` to fully configure it. Pair it together for example with a YAML-to-YAML transformer that takes the `docker-compose.yaml` as input and spits out this `values.yaml`, for this CUE seems to a be perfect candidate.
    - [Stakater application](https://github.com/stakater/application) - Generic Helm chart for deploying stateless applications on Kubernetes
3. Use the `docker-compose.yaml` file provided by the author and use one of the many template and deployment engines:
    - [Kompose](https://kompose.io/) - An official Kubernetes tool to migrate a docker compose file into Kubernetes manifests automatically. Problem is that it is severely limited even for a simple compose file and development is at a stall in 2025. Really only works as a blueprint for migrations.
    - [Cloud Development Kit for Kubernetes (cdk8s)](https://cdk8s.io/) - Use Python, Java, Typescript or Go to define your manifests. Every such CDK8s App synthesizes into Kubernetes Manifests. It is an NPM app.
    - [Timoni](https://timoni.sh/) and the [CUE language](https://cuelang.org/). Timoni is a helm-replacement (module=chart, bundle=IHC, instance=release), but CUE can be templated into YAML manifests themselves. CUE is a superset of JSON. One of the most promising solutions out there.
    - [Carvel](https://carvel.dev/) - The [ytt templating language](https://carvel.dev/ytt/) treats templates like true YAML, unlike Helm go-templates, based on YAML and Starlark. Carvel is a whole ecosystem of apps, the kapp CLI tool to install them, and a few other helper tools too. Has strong ties to VMWare. Another disadvantage is that one would still need to write all those lengthy YAML files, and all boilerplate things.
    - [Pulumi](https://github.com/pulumi/pulumi) - Write IaC in any language. Supports 120+ platforms. Kind of a replacement for Terraform, due to its massive IaC capabilities.
    - [Grafana Tanka](https://tanka.dev/) and the [JSonnet configuration language](https://jsonnet.org/). The language comes from one of Google's 20% projects. It is an extension of JSON.
    - [DHall-Kubernetes](https://github.com/dhall-lang/dhall-kubernetes) and the [DHall language](https://github.com/dhall-lang/dhall-lang) - Does not seem to be very active.
    - [KCL](https://github.com/kcl-lang/kcl) - Check the [comparison Wiki](https://www.kcl-lang.io/docs/user_docs/getting-started/intro) for a good explanation of these various languages. Also has a [CLI toolset](https://github.com/kcl-lang/cli)
4. [Artifact Hub](https://artifacthub.io/) - Like Docker Hub, but for Helm Charts, from anyone

## Usage

### Ansible inventory setup

Variables that are shared more widely than this group of Apps are not listed here, but in the more generic README files higher up in the folder structure. Only the variables shared by the Apps of this group are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |kubernetes.ingress_ips|all|M|The list of IP addresses handed out to the services exposed from the Kubernetes cluster|
    |kubernetes.internal_domain|all|M|The domain suffix of the services exposed from the Kubernetes cluster (e.g. `kubernetes.home`)|

## Extra settings

1. KubeSpray is used to setup the cluster and install some basic tools, but there are some things that the setup is not doing.

    ```bash
    ./common-ansible-run-playbook.sh --playbook kubernetes/configure-k8s-hosts.yaml --no-check
    ```

    - It raises `fs.inotify.max_user_instances` to 512.
    - It loads the `unconfined-userns` AppArmor profile, which lets the containers that use it create user namespaces despite Ubuntu's restriction on them (LaraPaper's transform runner, for its bubblewrap sandbox).

2. The etcd database is snapshotted every night on each controller node (`etcdctl snapshot save` at 02:15, verified with `snapshot status`). Snapshots are kept for 7 days in `~/etcd-backups/` of the Ansible user, locally on each controller node; they are not copied off the hosts.

    ```bash
    ./common-ansible-run-playbook.sh --playbook kubernetes/backups/setup-etcd-backup.yaml --no-check
    ```

3. Some cluster-wide manifests in `extra-manifests`:

    - `default-dns-ndots-mutatingadmissionpolicy.yaml` - A MutatingAdmissionPolicy that sets `ndots: 2` on every new Pod that does not set it itself, so external names do not go through all the search domains first
    - `service-nodelocaldns-metrics.yaml` - A metrics Service for NodeLocalDNS
    - `servicemonitor-nodelocaldns.yaml` - A ServiceMonitor so Prometheus scrapes NodeLocalDNS
    - `prometheusrule-dns.yaml` - Alerts for CoreDNS and NodeLocalDNS (the CoreDNS mixin's rules): all instances down, SERVFAIL ratio, latency, and forwarding to the upstream DNS servers

    Deploy them with:

    ```bash
    ./deploy-k8s.sh
    ```

## Tools

A lot of tools should be used with Kubernetes:

- [Kubectl](https://kubernetes.io/docs/reference/kubectl/) - The fundamental CLI tool to manage anything kubernetes-related
- [Helm](https://helm.sh/) - The Kubernetes package manager
- [Kustomize](https://github.com/kubernetes-sigs/kustomize) - Ability to modify Kubernetes manifests or even Helm charts via post-rendering, if something needs customization
- [Kompose](https://kompose.io/) - Convert existing Docker-compose YAML files into Kubernetes manifests. Perfect for converting any project into Kubernetes-native
- [Kubeconform](https://github.com/yannh/kubeconform) - Kubernetes Manifest validation
- [Krew](https://github.com/kubernetes-sigs/krew) - Extend kubectl with plugins
- [Oras](https://oras.land/) - OCI registry client - managing content like artifacts, images, packages
- [Kor](https://github.com/yonahd/kor) - A Golang Tool to discover unused Kubernetes Resources
- [Kubetail](https://www.kubetail.com/) - Real-time logging dashboard for Kubernetes. View logs in a terminal or a browser. Run anywhere - desktop, cluster, docker.
- [Pluto](https://github.com/FairwindsOps/pluto) - A cli tool to help discover deprecated apiVersions in Kubernetes
- [kubescape](https://kubescape.io/) - An open-source Kubernetes security platform for your IDE, CI/CD pipelines, and clusters. It includes risk analysis, security, compliance, and misconfiguration scanning, saving Kubernetes users and administrators precious time, effort, and resources.
- [Popeye](https://popeyecli.io/) - A Kubernetes cluster resource sanitizer
- [kube-linter](https://github.com/stackrox/kube-linter) - A static analysis tool that checks Kubernetes YAML files and Helm charts to ensure the applications represented in them adhere to best practices.
- [kubectx](https://kubectx.dev/) - Faster way to switch between clusters and namespaces in kubectl
- [kube-score](https://kube-score.com/) - Kubernetes object analysis with recommendations for improved reliability and security. kube-score actively prevents downtime and bugs in your Kubernetes YAML and Charts. Static code analysis for Kubernetes.

```bash
./common-ansible-run-playbook.sh --playbook kubernetes/tools/deploy-k8s-tools.yaml --no-check
./common-ansible-run-playbook.sh --playbook kubernetes/tools/configure-k8s-tools.yaml --no-check
```

Each tool also has its own `deploy-<tool>.yaml` in `kubernetes/tools/`, to install or upgrade a single one.

## Notable comments

- The inotify kernel settings were not high enough and the root user (id 0) had already used 128 instances which is the max number per user by default. Setting this a little bit higher avoids having for example log-tailing to error with "failed to create fsnotify watcher: too many open files", or in Loki, all of the Containers logged this error too.
  - To figure this out, one great tool is the [inotify-info](https://github.com/mikesart/inotify-info), which helps you understand the limits and the actual uses. Just check out the git repo, build the tool and then copy the binary to the target host.
- To troubleshoot network issues, often the problematic microservice is not good as it might be stripped down, without the necessary tools (nslookup, ping, etc...), so here comes `netshoot`, a network troubleshooter swiss-army-knife container. Simply start up an ephemeral one with this command, and test what you want:

    ```bash
    kubectl run tmp-shell --rm -i --tty --image nicolaka/netshoot -- bash
    ```

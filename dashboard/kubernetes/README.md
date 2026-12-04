# Kubernetes Dashboard

Manage Kubernetes clusters via a UI, not from the CLI. Observability, notifications, insights.

## Requirements

- Free and Open source, preferably 0$ cost
- Possibility to deploy inside Kubernetes or use on the local machine via kubeconfig files
  - In cluster deployment is good if one wants to manage one cluster from multiple locations/machines
  - Desktop app is good if one wants to manage many clusters from a single location/machine
- Possibility to integrate AI

## Contenders

### Desktop Apps

- [Lens](https://lenshq.io/) - The way the world runs Kubernetes. The core is free, but there are a lot of $$$ features (AI included).
  - [OpenLens](https://github.com/MuhammedKalkan/OpenLens) - Fork of Lens after Lens closed its source. Unmaintained as of 2025.
  - [FreeLens](https://freelensapp.github.io/) - Fork of OpenLens
- [Aptakube](https://aptakube.com/) - Modern, lightweight and multi-cluster Kubernetes GUI. Available on Windows, macOS and Linux. $$$
- [Octant](https://octant.dev/) - Highly extensible platform for developers to better understand the complexity of Kubernetes clusters. From VMWare. Archived in 2023.
- [Kanivet](https://kanivet.io/) - A keyboard-first Kubernetes desktop IDE for exploring, debugging, and managing all your clusters. Tree navigation, real-time logs, metrics, cost analysis, and more.
- [Kunobi Ninja](https://kunobi.ninja/)

### CLI Apps

- [K9s](https://k9scli.io/) - Kubernetes CLI To Manage Your Clusters In Style!
- [KDash](https://kdash-rs.github.io) - A simple and fast dashboard for Kubernetes

### Deployables

Often these are possible to also be used as desktop apps.

- [Dashboard](https://github.com/kubernetes-retired/dashboard) - General-purpose web UI for Kubernetes clusters. Archived in 2026.
- [Headlamp](https://headlamp.dev/) - A Kubernetes web UI that is fully-featured, user-friendly and extensible
- [Kite](https://github.com/kite-org/kite) - A lightweight, modern Kubernetes dashboard that unifies multi-cluster and resource management, enterprise-grade user governance (OAuth, RBAC, and audit logs), and AI agents in one workspace. Not just a tool, but more like a platform.
- [Kubewall](https://github.com/kubewall/kubewall) - Single-Binary Kubernetes Dashboard with Multi-Cluster Management & AI Integration. (OpenAI / Claude 4 / Gemini / DeepSeek / OpenRouter / Ollama / Qwen / LMStudio)
- [Devtron](https://devtron.ai/) - The only Kubernetes dashboard you need
- [Skyhook Radar](https://radarhq.io/) - The missing open source Kubernetes UI. Topology, event timeline, and service traffic — plus resource browsing and Helm management.
- [Helm Dashboard](https://github.com/komodorio/helm-dashboard) - The missing UI for Helm - visualize your releases

## Usage

### Ansible inventory setup

Variables that are shared more widely than this group of Apps are not listed here, but in the more generic README files higher up in the folder structure. Only the variables shared by the Apps of this group are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|

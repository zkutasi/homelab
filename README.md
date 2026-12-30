# Homelab by Zoltan Kutasi

This repository is the home of my homelab and various scripts and tool configs for it.
Separate README files are placed in each selected folder to further emphasize how the specific component can be used.

## Overview

All of this is a work in progress. The hardware is more or less final,
but the Infrastructure as Code aspects will evolve as well as the hosted Services will grow.

### Hardware

- 1x Digitus DN-19 16U-6/6-SW Rack & a bunch of extra stuff for it
- 1x TP-Link TL-SG3428X 24 Port Gigabit Switch + 4 Port SFP+
- 1x TP-Link TL-SG2008P JetStream 8 Port Gigabit Smart Switch PoE
- 3x Dell Optiplex Micro 7060 with i5-8500T, 32GB RAM, 256GB SSD + 1TB SSD
- 1x Synology 216+II with 2x6TB HDD
- 1x Synology 224+ with 2x12TB HDD
- 2x Raspberry Pi 4 32GB SD
- 1x Eaton Ellipse PRO 1600 DIN 1600VA UPS
- 1x External VPS with 1 vCPU and 512MB RAM
- 1x Intel NUC Kit 7i3DNHE with i3-7100U, 16GB RAM, 500GB SSD
- 1x Intel NUC Kit 7i3BNH with i3-7100U, 8GB RAM, 256GB SSD
- 1x Qotom mini PC appliance with 4x 1Gbps Ethernet ports
- 1x Self-built tower PC
  - Motherboard: Supermicro X11SSH-F
  - CPU: Intel Pentium G4560
  - RAM: 32GB
  - Storage: 256GB SSD + 8x 8TB HDD

And a bunch of smaller stuff.

![Architecture](architecture.drawio.png)

They consist of:

- 3x Dell Optiplex as a Proxmox cluster, hosting a Kubernetes cluster in 3 controller + 3 worker VMs
- 1x Synology NAS for Music
- 1x Synology NAS for Documents, Photos and work related stuff
- 1x Raspberry Pi 4 for Pi-hole DNS
- 1x Raspberry Pi 4 for a Dashboard screen
- 1x Qotom small appliance machine with 4x1Gbps Ethernet ports
- 1x VPS for essential things to host remotely (RustDesk for example)
- 1x NUC for HTPC purposes
- 1x NUC for private stuff (Windows)
- 1x Self-built tower PC for NAS with Movies, TVShows and co.

### Tech stacks

#### General tools

These are fundamental or general tools I built my infrastructure on or use it across the whole homelab.

| Logo | Name | Description |
| ---- | ---- | ----------- |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons/svg/docker.svg" alt="Docker"> | [Docker](https://www.docker.com/) | Docker is an open platform for developing, shipping, and running applications. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons/svg/proxmox.svg" alt="Proxmox"> | [Proxmox](https://www.proxmox.com) | Proxmox Virtual Environment is a complete open-source platform for enterprise virtualization. With the built-in web interface you can easily manage VMs and containers, software-defined storage and networking, high-availability clustering, and multiple out-of-the-box tools using a single solution. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons/svg/ubuntu.svg" alt="Ubuntu Server"> | [Ubuntu Server](https://ubuntu.com/server) | Base OS for anything requiring one |

#### Automation & GitOps stack

Automating the setup of the hosts and apps, keeping the versions up-to-date and reconciling what is deployed.

| Logo | Name | Description |
| ---- | ---- | ----------- |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons/svg/ansible.svg" alt="Ansible"> | [Ansible](https://www.ansible.com) | Ansible is a radically simple IT automation platform that makes your applications and systems easier to deploy and maintain. Automate everything from code deployment to network configuration to cloud management, in a language that approaches plain English, using SSH, with no agents to install on remote systems. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons/svg/hashicorp-terraform.svg" alt="Terraform"> | [Terraform](https://developer.hashicorp.com/terraform) | Terraform enables you to safely and predictably create, change, and improve infrastructure. It is a source-available tool that codifies APIs into declarative configuration files that can be shared amongst team members, treated as code, edited, reviewed, and versioned. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/svg/renovate.svg" alt="Renovate"> | [Renovate](https://www.mend.io/renovate/) | Cross-platform Dependency Automation by Mend.io |
| <img width="32" src="https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/svg/flux-cd.svg" alt="Flux"> | [Flux](https://fluxcd.io/) | Open and extensible continuous delivery solution for Kubernetes. Powered by GitOps Toolkit. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/semaphore-ui.svg" alt="Semaphore UI"> | [Semaphore UI](https://semaphoreui.com/) | Modern UI and powerful API for Ansible, Terraform/OpenTofu/Terragrunt, PowerShell and other DevOps tools. |

#### Networking stack

| Logo | Name | Description |
| ---- | ---- | ----------- |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons/svg/pi-hole.svg" alt="Pi-hole"> | [Pi-hole](https://pi-hole.net/) | A black hole for Internet advertisements |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons/svg/unbound.svg" alt="Unbound"> | [Unbound](https://www.nlnetlabs.nl/projects/unbound/about/) | Used with Pi-hole, to bypass public DNS Servers |
| | [Nebula-sync](https://github.com/lovelaze/nebula-sync) | Synchronize configuration of multiple Pi-hole v6.x instances. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/caddy.svg" alt="Caddy"> | [Caddy](https://github.com/caddyserver/caddy) | Fast and extensible multi-platform HTTP/1-2-3 web server with automatic HTTPS |

#### Backups stack

| Logo | Name | Description |
| ---- | ---- | ----------- |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/borgmatic.svg" alt="Borgmatic"> | [Borgmatic](https://torsion.org/borgmatic/) | Simple, configuration-driven backup software for servers and workstations |
| <img width="32" src="https://media.sys.truenas.net/apps/borgwarehouse/icons/icon.svg" alt="Borgwarehouse"> | [Borgwarehouse](https://borgwarehouse.com/) | A fast and modern WebUI for a BorgBackup's central repository server. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/kopia.svg" alt="Kopia"> | [Kopia](https://kopia.io/) | Cross-platform backup tool for Windows, macOS & Linux with fast, incremental backups, client-side end-to-end encryption, compression and data deduplication. CLI and GUI included. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/png/urbackup.png" alt="UrBackup"> | [UrBackup](https://www.urbackup.org/) | UrBackup is an easy to setup Open Source client/server backup system, that through a combination of image and file backups accomplishes both data safety and a fast restoration time. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/portabase.svg" alt="Portabase"> | [Portabase](https://portabase.io/) | Database backup & restore tool for PostgreSQL, MySQL, MsSQL, MariaDB, Firebird SQL, SQLite, MongoDB, Redis, Files and Docker Volume |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/databasus.svg" alt="Databasus"> | [Databasus](https://databasus.com/) | PostgreSQL backup tool with Point-In-Time-Recovery and restore verification |

#### Kubernetes infrastructure stack

| Logo | Name | Description |
| ---- | ---- | ----------- |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons/svg/kubernetes.svg" alt="Kubernetes"> | [Kubernetes](https://kubernetes.io/) | Orchestrate containerized applications |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons/svg/helm.svg" alt="Helm"> | [Helm](https://helm.sh/) | A package manager for Kubernetes |
| <img width="32" src="https://raw.githubusercontent.com/rook/artwork/master/logo/blue.svg" alt="Rook Ceph"> | [Rook Ceph](https://rook.io) | Storage Orchestration for Kubernetes |
| <img width="32" src="https://avatars.githubusercontent.com/u/60239468?s=200&v=4" alt="MetalLB"> | [MetalLB](https://metallb.io/) | A network load-balancer implementation for Kubernetes using standard routing protocols |
| <img width="32" src="https://github.com/jetstack/cert-manager/raw/master/logo/logo.png" alt="Cert Manager"> | [Cert Manager](https://cert-manager.io/) | Automatically provision and manage TLS certificates in Kubernetes |
| <img width="32" src="https://avatars.githubusercontent.com/u/54918165?s=200&v=4" alt="Contour"> | [Contour](https://projectcontour.io/) | Contour is a Kubernetes ingress controller using Envoy proxy. |
| <img width="32" src="https://github.com/kubernetes-sigs/external-dns/raw/master/docs/img/external-dns.png" alt="ExternalDNS"> | [ExternalDNS](https://github.com/kubernetes-sigs/external-dns) | Configure external DNS servers dynamically from Kubernetes resources |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/postgresql.svg" alt="CNPG"> | [CloudNativePG](https://cloudnative-pg.io/) | The open-source platform designed to seamlessly manage the entire operational lifecycle of PostgreSQL databases within Kubernetes |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/seaweedfs.svg" alt="SeaweedFS"> | [SeaweedFS](https://seaweedfs.com/) | SeaweedFS is a distributed storage system for object storage (S3), file systems, and Iceberg tables, designed to handle billions of files with O(1) disk access and effortless horizontal scaling. |

#### Media stack

Manage my Movies, Music, Books, Photos and all media files.

| Logo | Name | Description |
| ---- | ---- | ----------- |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/openmediavault.svg" alt="OMV"> | [OpenMediaVault](https://www.openmediavault.org/) | openmediavault is the next generation network attached storage (NAS) solution based on Debian Linux. It contains services like SSH, (S)FTP, SMB/CIFS, DAAP media server, RSync, Kubernetes and many more ready to use. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons/svg/emby.svg" alt="Emby"> | [Emby](https://emby.media/) | Bringing all of your home videos, music, and photos together into one place has never been easier. Your personal Emby Server automatically converts and streams your media on-the-fly to play on any device. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons/svg/kodi.svg" alt="Kodi"> | [Kodi](https://kodi.tv/) | Kodi is an award-winning free and open source home theater/media center software and entertainment hub for digital media. With its beautiful interface and powerful skinning engine, it's available for Android, BSD, Linux, macOS, iOS, tvOS and Windows. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons/svg/plex.svg" alt="Plex"> | [Plex](https://www.plex.tv/) | Don’t just store your movies and music—experience it like never before. Plex personal media server magically scans and organizes your files, sorting your media intuitively and beautifully. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/jellyfin.svg" alt="Jellyfin"> | [Jellyfin](https://jellyfin.org/) | The Free Software Media System - Server Backend & API |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/crosswatch.svg" alt="Crosswatch"> | [Crosswatch](https://github.com/cenodude/CrossWatch) | Synchronize your data across media servers, media agents and trackers. Keep your movies and shows in sync, no matter where you watch. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/png/autopulse.png" alt="Autopulse"> | [Autopulse](https://autopulse.dancodes.online/autopulse/) | automated lightweight service that updates media servers like Plex and Jellyfin based on notifications from media organizers like Sonarr and Radarr |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons/svg/beets.svg" alt="Beets"> | [Beets](https://beets.io/) | music library manager and MusicBrainz tagger |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/grimmory.svg" alt="Grimmory"> | [Grimmory](https://grimmory.org/) | A self-hosted library for your ebooks, comics, and audiobooks. Grimmory is an independent community fork of [BookLore](https://github.com/booklore-app/booklore). |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/shelfmark.svg" alt="Shelfmark"> | [Shelfmark](https://github.com/calibrain/shelfmark) | Shelfmark is a self-hosted web interface for searching and requesting books and audiobooks across multiple sources. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/immich.svg" alt="Immich"> | [Immich](https://immich.app/) | High performance self-hosted photo and video management solution. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/navidrome.svg" alt="Navidrome"> | [Navidrome](https://www.navidrome.org/) | An open source web-based music collection server and streamer. It gives you freedom to listen to your music collection from any browser or mobile device. It's like your personal Spotify! |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/paperless-ngx.svg" alt="Paperless"> | [Paperless-NGX](https://docs.paperless-ngx.com/) | A community-supported supercharged document management system: scan, index and archive all your documents |

#### Monitoring stack

| Logo | Name | Description |
| ---- | ---- | ----------- |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons/svg/grafana-alloy.svg" alt="Alloy"> | [Alloy](https://grafana.com/docs/alloy/latest/) | Grafana Alloy combines the strengths of the leading collectors into one place. Whether observing applications, infrastructure, or both, Grafana Alloy can collect, process, and export telemetry signals to scale and future-proof your observability approach. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons/svg/prometheus.svg" alt="Prometheus"> | [Prometheus](https://prometheus.io) | The Prometheus monitoring system and time series database. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons/svg/loki.svg" alt="Loki"> | [Loki](https://grafana.com/oss/loki/) | Loki is a horizontally scalable, highly available, multi-tenant log aggregation system inspired by Prometheus. It is designed to be very cost effective and easy to operate. It does not index the contents of the logs, but rather a set of labels for each log stream. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons/svg/grafana.svg" alt="Grafana"> | [Grafana](https://grafana.com) | Grafana Open Source Software (OSS) enables you to query, visualize, alert on, and explore your metrics, logs, and traces wherever they’re stored. Grafana data source plugins enable you to query data sources including time series databases like Prometheus and CloudWatch, logging tools like Loki and Elasticsearch, NoSQL/SQL databases like Postgres, CI/CD tooling like GitHub, and many more. Grafana OSS provides you with tools to display that data on live dashboards with insightful graphs and visualizations. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/influxdb.svg" alt="InfluxDB"> | [InfluxDB](https://www.influxdata.com/) | Scalable datastore for metrics, events, and real-time analytics |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/beszel.svg" alt="Beszel"> | [Beszel](https://beszel.dev/) | Lightweight server monitoring with historical data, docker stats, and alerts. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/gatus.svg" alt="Gatus"> | [Gatus](https://gatus.io/) | Automated developer-oriented status page with alerting and incident support |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/patchmon.svg" alt="Patchmon"> | [PatchMon](https://patchmon.net/) | Linux Patch Management & Automation Platform |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons/svg/network-ups-tools.svg" alt="Network UPS Tools"> | [Network UPS Tools](https://networkupstools.org/) | The primary goal of the Network UPS Tools (NUT) project is to provide support for Power Devices, such as Uninterruptible Power Supplies, Power Distribution Units, Automatic Transfer Switches, Power Supply Units and Solar Controllers. NUT provides a common protocol and set of tools to monitor and manage such devices, and to consistently name equivalent features and data points, across a vast range of vendor-specific protocols and connection media types. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/png/nutify.png" alt="Nutify"> | [Nutify](https://github.com/DartSteven/Nutify) | Modern web-based UPS monitoring system with real-time data visualization, alerts, and comprehensive reporting. Docker-ready with multi-architecture support. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/peanut.svg" alt="PeaNUT"> | [PeaNUT](https://github.com/Brandawg93/PeaNUT) | A tiny dashboard for Network UPS Tools |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons/svg/speedtest-tracker.svg" alt="Speedtest tracker"> | [Speedtest tracker](https://github.com/alexjustesen/speedtest-tracker) | Speedtest Tracker is a self-hosted application that monitors the performance and uptime of your internet connection. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/png/smokeping.png" alt="SmokePing"> | [SmokePing](https://oss.oetiker.ch/smokeping/) | SmokePing is a deluxe latency measurement tool. It can measure, store and display latency, latency distribution and packet loss. SmokePing uses RRDtool to maintain a longterm data-store and to draw pretty graphs, giving up to the minute information on the state of each network connection. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/yadnsb.svg" alt="YaDNSb"> | [YaDNSb](https://github.com/butialabs/yadnsb) | A DNS performance testing IPv4, IPv6, DNS over HTTPS (DoH), DNS over TLS (DoT), and DNS over QUIC (DoQ). |
| | [Arpwatch](https://www.kali.org/tools/arpwatch/) | Arpwatch maintains a database of Ethernet MAC addresses seen on the network, with their associated IP pairs. Alerts the system administrator via e-mail if any change happens, such as new station/activity, flip-flops, changed and reused old addresses. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/netalertx.svg" alt="NetAlertX"> | [NetAlertX](https://netalertx.com/) | Centralized network visibility and continuous asset discovery. Monitor devices, detect change, and stay aware across distributed networks. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/glances.svg" alt="Glances"> | [Glances](https://github.com/nicolargo/glances) | Glances an Eye on your system. A top/htop alternative for GNU/Linux, BSD, macOS and Windows operating systems. |

#### Notifications stack

Everything goes through Apprise and fan out into the push services. Every notification/email worth it becomes a push event. Or an Alert in Prometheus/Alertmanager.

| Logo | Name | Description |
| ---- | ---- | ----------- |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/apprise.svg" alt="Apprise"> | [Apprise](https://appriseit.com/) | Push Notifications that work with just about every platform! |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/pushover.svg" alt="Pushover"> | [Pushover](https://pushover.net/) | Pushover makes it easy to get real-time notifications on your Android, iPhone, iPad, and Desktop (Android Wear and Apple Watch, too!) |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/ntfy.svg" alt="Ntfy"> | [Ntfy](https://ntfy.sh/) | Send push notifications to your phone or desktop using PUT/POST |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/gotify.svg" alt="Gotify"> | [Gotify](https://gotify.net/) | A simple server for sending and receiving messages in real-time per WebSocket. (Includes a sleek web-ui) |
| | [Mailrise](https://mailrise.xyz/) | An SMTP gateway for Apprise notifications. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/png/alertmanager.png" alt="AlertManager"> | [Alertmanager](https://prometheus.io/docs/alerting/latest/alertmanager/) | Handles alerts sent by client applications such as the Prometheus server. It takes care of deduplicating, grouping, and routing them to the correct receiver integration such as email, PagerDuty, or OpsGenie. It also takes care of silencing and inhibition of alerts. |

#### Management stack

These are services that allow me to manage certain aspects of the infrastructure, being containers, remote desktop, SSH, network or any hardware, like a UPS.

| Logo | Name | Description |
| ---- | ---- | ----------- |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/png/dockhand.png" alt="Dockhand"> | [DockHand](https://dockhand.pro) | Docker management you will like. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons/svg/portainer.svg" alt="Portainer"> | [Portainer](https://www.portainer.io/) | Making Docker and Kubernetes management easy. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/rustdesk.svg" alt="RustDesk"> | [RustDesk](https://rustdesk.com/) | An open-source remote desktop application designed for self-hosting, as an alternative to TeamViewer. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/termix.svg" alt="Termix"> | [Termix](https://docs.termix.site/) | Self-hosted SSH and remote desktop management. |

#### Security stack

Protecting the hosts, scanning for vulnerabilities, and keeping secrets and passwords safe.

| Logo | Name | Description |
| ---- | ---- | ----------- |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/wazuh.svg" alt="Wazuh"> | [Wazuh](https://wazuh.com/) | The Open Source Security Platform. Unified XDR and SIEM protection for endpoints and cloud workloads. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/openvas.svg" alt="OpenVAS"> | [OpenVAS](https://www.openvas.org/) | A full-featured vulnerability scanner. Its capabilities include unauthenticated and authenticated testing, various high-level and low-level internet and industrial protocols, performance tuning for large-scale scans and a powerful internal programming language to implement any type of vulnerability test. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/png/fail2ban.png" alt="Fail2Ban"> | [Fail2Ban](https://github.com/fail2ban/fail2ban) | Daemon to ban hosts that cause multiple authentication errors |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/vaultwarden.svg" alt="Vaultwarden"> | [Vaultwarden](https://github.com/dani-garcia/vaultwarden) | Unofficial Bitwarden compatible server written in Rust, formerly known as bitwarden_rs |
| | [SOPS](https://getsops.io/) & [age](https://github.com/FiloSottile/age) | Encrypting secrets so they can still be committed and version-controlled in git |

#### Others

| Logo | Name | Description |
| ---- | ---- | ----------- |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/homepage.svg" alt="Homepage"> | [Homepage](https://gethomepage.dev/) | A highly customizable homepage (or startpage / application dashboard) with Docker and service API integrations. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/glance.svg" alt="Glance"> | [Glance](https://github.com/glanceapp/glance) | A self-hosted dashboard that puts all your feeds in one place |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/trmnl.svg" alt="LaraPaper"> | [LaraPaper](https://github.com/usetrmnl/larapaper) | A self-hosted TRMNL server that serves screens to e-paper displays |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/wygiwyh.svg" alt="WYGIWYH"> | [WYGIWYH](https://github.com/eitchtee/WYGIWYH) | A simple but powerful self-hosted finance tracker |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons/png/convertx.png" alt="ConvertX"> | [ConvertX](https://github.com/C4illin/ConvertX) | Self-hosted online file converter. Supports 1000+ formats |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons/svg/it-tools.svg" alt="IT Tools"> | [IT Tools](https://github.com/CorentinTh/it-tools) | Collection of handy online tools for developers, with great UX. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons/png/omnitools.png" alt="Omni Tools"> | [Omni Tools](https://github.com/iib0011/omni-tools) | Self-hosted collection of powerful web-based tools for everyday tasks. No ads, no tracking, just fast, accessible utilities right from your browser! |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/bentopdf.svg" alt="BentoPDF"> | [BentoPDF](https://www.bentopdf.com) | The Privacy First PDF Toolkit |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/cyberchef.svg" alt="CyberChef"> | [Cyberchef](https://github.com/gchq/CyberChef) | The Cyber Swiss Army Knife - a web app for encryption, encoding, compression and data analysis |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/mazanoke.svg" alt="Mazanoke"> | [Mazanoke](https://mazanoke.com/) | A self-hosted local image optimizer that runs in your browser |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/networking-toolbox.svg" alt="Networking Toolbox"> | [Networking Toolbox](https://github.com/lissy93/networking-toolbox) | 100+ offline-first networking tools and utilities |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/pdfcraft.svg" alt="PDFCraft"> | [PDFCraft](https://pdfcraft.devtoolcafe.com/) | A free, privacy-focused PDF toolkit that runs entirely in your browser. With 90+ professional tools, you can edit, convert, merge, split, and secure your PDF files without ever uploading them to a server. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/png/reubah.png" alt="Reubah"> | [Reubah](https://github.com/dendianugerah/reubah) | a web-based tool for processing images and converting documents with a simple interface |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/png/snapotter.png" alt="SnapOtter"> | [SnapOtter](https://snapotter.com/) | Open-source, self-hosted file-processing tool. Convert, compress, OCR, transcribe & run local AI across image, video, audio, PDF & documents, via UI, REST API & pipelines. Your files never leave your network. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/stirling-pdf.svg" alt="Stirling PDF"> | [Stirling PDF](https://www.stirlingpdf.com/) | No1 PDF Application on GitHub that lets you edit PDFs on any device anywhere |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/transmute.svg" alt="Transmute"> | [Transmute](https://transmute.sh/) | Self hosted file converter and compression tool for images, video, audio, json, excel and more. Supports over 3,000 conversions! |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/vert.svg" alt="Vert"> | [Vert](https://vert.sh/) | The next-generation file converter. Open source, fully local* and free forever. |
| <img width="32" src="https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/web-check.svg" alt="Web-Check"> | [Web-Check](https://web-check.xyz/) | All-in-one OSINT tool for analysing any website |

### Development

I am using VS Code, with a few plugins and tricks:

- Remote SSH - Writing code on my Windows PC, but using it to enter into a Linux host that has a few things installed (Git, Ansible, Terraform, Kubernetes toolings, etc...)
- Drawing pictures with Draw.io
- GitHub Copilot - To help me with some code completion and writing faster
- Vscode-sops - Encrypting secrets in the repository with [SOPS](https://github.com/getsops/sops) and [age](https://github.com/FiloSottile/age)
- Support for Jinja, Python, Ansible and any languages required
- Run Terminal Command - A simple extension to allow me to run arbitrary commands by right clicking on files in the Explorer window.

### Repository layout and conventions

How this repository is organised and the conventions every App follows. Follow these when adding or changing anything; when a change needs to break one, decide it explicitly instead of drifting.

#### Folder structure

- The top-level folders are categories (monitoring, media, backups, etc...), sometimes with sub-categories. Their README describes the requirements and the investigated contenders for that kind of App.
- Each App has its own folder below its category, with a README describing the setup, the inventory variables, the deployment and any notable comments.
- Apps with more than one component split them into sub-folders: `central` for the main component and `agents` for what runs on the other hosts, or `k8s`, `docker` and `host` when the same App can be deployed in multiple ways.
- Shared helpers live in the repository root as `common-*.sh`, reusable Ansible roles in `automation/ansible/roles`, the scaffolding for new Apps and the README tooling (the variable-table generator, the variables files' schema) in `_templates`, and the tests in `_tests`.
- Top-level folders starting with `_` hold the repository's own infrastructure (scaffolding, tooling, tests), not Apps; an App's own test inventories stay in its `tests/inventories` folder.

#### File naming

- Playbooks of an App: `deploy-<app>.yaml`, `undeploy-<app>.yaml`, `configure-<app>.yaml` and `generate-configuration.yaml`; host setup playbooks: `setup-<topic>.yaml`.
- Task files that are only included by another playbook: `tasks-<topic>.yaml`. They are never run on their own.
- Kubernetes scripts: `deploy-k8s.sh` and `undeploy-k8s.sh`.
- YAML files use the `.yaml` extension. Jinja templates end in `.j2` and live under the App's `config/templates/`, static files under `config/static/`.

#### Where commands run

- Ansible playbooks are executed from the repository root through the `common-ansible-run-playbook.sh` wrapper, passing the playbook path relative to the root. It runs in check and diff mode by default, so nothing changes until `--no-check` is added; secrets in the diffs are masked (see Templates, private files and secrets). It prints its full command line first, `--extra-args` included, so never pass a secret through `--extra-args`. It refuses to run from any other folder, unless that folder has its own `ansible.cfg`, since the execution environment would otherwise not see the repository's `ansible.cfg`.
- `--quiet` on the wrapper shows only what changed or failed, with diffs and the play recap: timing callbacks, ok and skipped hosts, colours, ansible-runner's escape sequences and blank lines are dropped, and stderr is merged into the output. The exit code stays the playbook's.
- Kubernetes deployment scripts (`deploy-k8s.sh` and `undeploy-k8s.sh`) are executed from the folder containing the script, as they pick up the files lying next to them.
- Terraform runs through `common-terraform.sh`, with the project folder given with `--project <folder>`.
- `--quiet` on the `deploy-k8s.sh` script of a Helm-based App, passed on to `common-deploy-helm.sh` (also through `common-deploy-cnpg.sh`), leaves out the chart's notes, by far the longest part of Helm's output. The other Kubernetes helpers print a line per object and have no `--quiet`.
- Scripts never change their own working directory; paths relative to the caller's directory are deliberate. Where a script needs the repository root, it builds the path from `git rev-parse --show-toplevel`.

#### Prerequisites on the control host

- Ansible runs inside a locally built execution environment (a container image with Ansible and all required collections), built once with `automation/ansible/deploy-ansible.sh` (`--quiet` shows only errors and the build's steps).
- The Ansible inventory lives in a separate private git repository, cloned into `automation/ansible/homelab-ansible-inventory`. It is ignored by this repository, so no host details or passwords end up here.
- The scripts call a few command-line tools directly: `kubectl`, `helm`, `kompose`, `kustomize`, `sops`, `age`, `curl`, `jq` and the Go-based `yq` (mikefarah/yq v4; the Python `yq` wrapper of the same name doesn't work).
- The repository's own playbooks install them:
  - `basics/setup-packages.yaml`;
  - the `kubernetes/tools` playbooks;
  - the ones in `security/secret-mgmt/age-sops`.

#### Shell scripts

- Shebang `#!/bin/bash`, and the file is executable.
- No strict mode (`set -e`, `set -euo pipefail`); where a failure would go unnoticed, a targeted check is added on that one command instead. Every `cd`, `pushd` and `popd` carries its own `|| exit 1` (shellcheck SC2164).
- Variables in `UPPER_CASE`, referenced as `"${VAR}"`, except very short ones that can't hold a space (like `NS`), which are written bare as `$NS`, except inside array assignments (`CMD=(… "$NS")`), where shellcheck needs them quoted. Messages start with `ERROR:`, `WARNING:` or `INFO:`.
- Every script, App wrappers included, parses its arguments in a `while [ $# -ge 1 ]; do case "$1" in … esac; shift; done` loop, even when it only passes them on, so all scripts look alike and options can be added later. The common scripts reject unknown parameters with an error plus the usage, and offer `--help`.
- App wrappers stay thin:
  - they set `NS`, `RELEASE_NAME`, `CHART_NAME`, `VERSION` etc.;
  - they collect their arguments in that loop into the `EXTRA_PARAMS` array (after any fixed options of their own, like `EXTRA_PARAMS=(--delete-namespace 0)`) and pass them on as `"${EXTRA_PARAMS[@]}"`;
  - they call the matching helper through `"$(git rev-parse --show-toplevel)"/common-<x>.sh`.
- Other scripts that call a common script with fixed options of their own (the kubespray `run-install.sh` and `run-upgrade.sh`, `update-homelab-config.sh`) pass every other argument on in the same `EXTRA_PARAMS` way, so the common script's options, like `--quiet` or `--limit`, work through them without being declared twice.
- A tool is written in one language: Bash, with `yq` and `jq` for any YAML or JSON work, never mixed with Python helpers. Ansible playbooks it runs stay separate files.

#### Ansible

- Modules by fully qualified name (`ansible.builtin.copy`, `community.docker.docker_compose_v2`, …), and file modes as quoted strings (`mode: "0644"`).
- `ansible.cfg` sets `jinja2_native = True`: whenever a whole `{{ … }}` value could look like a number (versions, tags, IDs), the filter chain ends with `| string`, otherwise it is silently turned into an int or float.
- Inventory variables are nested per App: one dictionary named after the App (`app.port`, `app.admin_password`), or after a topic for settings Apps share (`email.server`). `ansible.cfg` sets `hash_behaviour = merge`, so an App's keys can come from `group_vars/all`, a group and a host at once, and a host overrides single keys, never the whole dictionary (lists are still replaced whole). Ansible's own variables (`ansible_*`) and a few single-concept ones keep flat names.
  - A value that refers to another key of its own dictionary, or to a fact (`ansible_user_dir`), keeps a flat name (`email_full`, `docker_compose_rootdir`): ansible-core 2.17, as pinned in the execution environment, templates a whole dictionary whenever one of its keys is read, so such a value would recurse or need facts wherever the dictionary is used.
- Privileged tasks inside roles set their own `become: true`, handlers included.
- Anything that talks to Docker uses the host's settings, like the shared role does: `become: "{{ docker.with_sudo }}"` and `docker_cli: "{{ docker.cli_path }}"`, with App folders under `{{ docker_compose_rootdir }}`, never a hardcoded path.
- Plays target inventory groups named after a role, never single host names; host-specific template and script folders are named after the host.
  - Combinations use host patterns, not Jinja set filters: `docker:!external`, `smart:&docker`, `dnsserver[0]`.
- Playbooks work in check mode: read-only lookups run with `check_mode: false`, and later tasks tolerate what a skipped write would have created.
  - The `rest-api` role runs GETs in check mode; a non-GET call that only reads or logs in (or out) sets `rest_api_run_in_check_mode: true`. Every other call is a write: it reports changed, and in check mode, which skips it, the role reports it as changed instead, so callers make a write only for what the App lacks.
- Services are restarted through handlers on actual changes, not unconditionally.
- An undeploy removes everything the deploy and its configure playbooks created, and can be re-run without failing.
- A configure playbook that registers inventory items in an App (hosts, agents, records) keeps the App in sync with the inventory: it also deletes the entries it manages whose item has left the inventory.
  - It compares with the whole group, not only the hosts of a `--limit`ed run, and deletes only entries of the kind it creates, so entries added on the UI by other means stay.
  - Data that can't be recreated, like backup repositories, is never deleted this way: the playbook only reports it.
- A configure playbook hardcodes none of the setup choices it applies to an App (names, URLs, the items it creates in it): each comes from an inventory variable declared in the App's `variables.yaml`, with a `default()` where a sensible default exists, and items of a kind are a list it loops over. Fixed facts (API endpoints, system file paths) and sets the repository itself decides on (the tools it installs) stay in the playbook.

#### Templates, private files and secrets

- Anything that depends on the inventory (passwords, hostnames, IPs, domains) is never written directly: a `generate-configuration.yaml` playbook renders the `config/templates/**/*.j2` templates into `*-private.yaml` files. Every file with `private` in its name is ignored by git (except templates and `_encrypted` copies) and encrypted by `sops.sh --encrypt-all`.
- When such a private file has to be kept in the repository, its SOPS-encrypted copy is committed with the `_encrypted` suffix. A pre-commit hook makes sure the encrypted copies are up-to-date with the decrypted ones.
- Loops in templates that produce files are sorted (`{% for host in groups['x'] | sort %}`, and `| sort` after `difference`, `union`, `intersect` and `symmetric_difference`), so the generated files stay stable between runs.
- A `ca.key` may only be committed as a symlink to the SOPS-managed key.
- `sops.sh` encrypts in binary mode with a single age key, passed on the command line; a `.sops.yaml` only comes with a second recipient, such as a backup key. `--redecrypt-all` deliberately recreates every plaintext from its `_encrypted` copy, overwriting local changes.
- Secrets never show in output, logs or diffs, and never land in git or another shared place.
  - The stdout callback `masked_default` (`automation/ansible/callback_plugins/`) replaces the values of inventory variables whose names contain `password`, `passwd`, `token`, `secret`, `api_key`/`apikey`, `authkey`, `passphrase`, `authentication` or a `pat` word, or end in `_key` or `_pass` (also keys at any depth inside a variable, after templating), and their base64 form, with `********` in task results and diffs. So secret variables are named that way; values under 6 characters are left alone.
  - Secrets that tasks return, such as API tokens, JWTs, session ids and cookies, are learned from the task results: values of 16 characters or more under keys named like the variables above, or containing `jwt`, `sid`, `cookie`, `session` or `authorization`, are masked from that result on. They are still never printed with `debug`.
  - `_tests/run.sh --render` runs with diffs on and fails when a value of a secret-named test inventory variable shows unmasked in the output.
  - `ansible.cfg` sets `no_target_syslog`, so modules don't log their arguments to the targets' journals. Tasks that pass a secret on a command line also set `no_log: true`; the command still shows in `ps` while it runs.
  - `_tests/run.sh --lint` fails when a task passes a secret-named variable to `command`, `shell`, `raw` or a Docker exec, slurps a key or `.pw` file, or builds a k8s Secret from templated data, without `no_log: true`.
  - `_tests/run.sh --molecule` also runs a fixture playbook (`automation/ansible/molecule/masked-default/`) with diffs and `-v`, and fails when a secret it learns at run time shows unmasked: a token, JWT or session cookie from a task's result printed by `debug` or a failure, or a `*_key` fact read from a host file in the removed line of a later play's diff.
- An App's API keys and tokens that its consumers use are generated and fetched at deploy time the App's official way (its API, CLI or environment), with the App's admin credentials from the inventory where its API needs them, never by writing into its database. A key stays a manual step on the App's UI, kept in the inventory, only when the API returns it once, at creation, so a playbook couldn't find it again on the next run.
- Generated secrets are random letters and digits of the length their `variables.yaml` description names (12 for database passwords), e.g. from `dd if=/dev/urandom bs=1 count=N status=none | base64 | tr -dc 'a-zA-Z0-9' | head -c N`, with `N` that length. Only a secret whose App needs another format names its own generator.

#### Docker Apps

- Each App has a `docker-compose.yaml.j2` template, filled in from the Ansible inventory, plus a `deploy-<app>.yaml` and `undeploy-<app>.yaml` playbook.
- The deploy playbook pins the image versions and lists the folders and config files to create. A shared Ansible role renders everything into its own folder per App under `docker_compose_rootdir` (usually `~/docker-compose`) on the target host and starts the stack.
- Each service:
  - sets `container_name`, `hostname: {{ id }}-<container_name>`, `restart: unless-stopped` (`restart: no` for services that run once and exit, like setup or check helpers) and `TZ: {{ timezone }}` (plus `PUID`/`PGID` where the image supports them);
  - takes its image from an entry of the deploy playbook's `requested_image_version`;
  - mounts its folders from below `{{ docker_compose_rootdir }}/{{ docker_compose_projectname }}`;
  - waits for its dependencies with `condition: service_healthy` (or `service_completed_successfully` for one-shot helpers).
- Each App runs as a non-root user, unless it needs root:
  - an image that honours `PUID`/`PGID` gets them, and drops to that user itself;
  - an image that ignores them gets `user: "{{ ansible_user_uid }}:{{ ansible_user_gid }}"`; the variables stay;
  - an image that runs as its own non-root user is left as it is;
  - an App that needs root (devices, raw sockets, the Docker API) or whose image can't run as another user keeps root, and its README says why under Notable comments.
  - Check the real user on the running container, as images may ignore these settings.
- Undeploying an App runs `docker compose down` removing its volumes and images, then deletes its whole folder under `docker_compose_rootdir`, including all of its data and configuration. Back up anything worth keeping first.

#### Kubernetes Apps

- Each App has its own `deploy-k8s.sh` and `undeploy-k8s.sh`, which are thin wrappers around the shared `common-*.sh` scripts in the repository root (for Helm charts, Kustomize, Kompose, plain manifests and CloudNativePG databases).
- Run `deploy-k8s.sh` and `undeploy-k8s.sh` from the App's own folder, as they read their files relative to the current folder. They refuse to run anywhere else.
- Helm values are split into three files: `app-values.yaml` for the general settings, `app-values-dimensioning.yaml` for the resource requests, limits and storage sizes, and `app-values-private.yaml` for anything secret.
- Each App's pods run as a non-root user (`runAsNonRoot: true`), unless they need root; such an exception is explained in the App README under Notable comments.
- Any additional raw manifest (ingress, certificates, scrape configs, alert rules, etc...) goes into the `extra-manifests` folder and is applied together with the App. The HTTPProxy and Certificate manifests are templates under `config/templates/extra-manifests/` using `{{ kubernetes.internal_domain }}`, never static files with a hardcoded domain.
- The HTTPProxy's `corsPolicy` allows only origins under the two internal domains (`reverseproxy.internal_domain` and `kubernetes.internal_domain`), without credentials, so only the homelab's own pages (such as a dashboard's widgets) can read another App's answers; Caddy's `(cors)` snippet does the same for the Docker Apps.
  - The route's `responseHeadersPolicy` removes the App's own `Access-Control-*` headers, since some Apps send their own open CORS headers and Envoy would pass them through; the `corsPolicy` headers are added after that removal. Caddy's `reverse_proxy` does the same with `header_down -Access-Control-*`.
- An App's URL (callback URLs, CORS origins, its public host, the API its playbooks call) comes from an inventory variable of the App, never built from `kubernetes.internal_domain` or `reverseproxy.internal_domain` in a template or playbook; another App's templates and playbooks use the same variable. Only the App's own HTTPProxy and Certificate manifests use the domain, and the reverse proxy's routes and the uptime monitors generated from `exposed_services` combine each service's `proxy_url_prefix` with it.
- The uptime monitors and dashboards check each App by its HTTPProxy's root URL. Only an App whose main page can't be checked that way names another path in the `homelab/health-endpoint` HTTPProxy annotation; a dashboard that can't fall back to the root URL adds a status check only for those.
- Manifests never set `metadata.namespace`; the deploy helper supplies it with `-n $NS`. The only exception is where the API needs it inside the object, like a ClusterRoleBinding's ServiceAccount subject.
- Undeploying an App deletes its namespace, and with it every volume (PVC) and its data. Cluster-wide objects created by a Kustomize App are deleted explicitly before that. Apps sharing a namespace with others keep the namespace, and their StatefulSet volumes usually survive.
- What happens to a Helm App's CRDs on undeploy is up to its chart's defaults; the scripts never remove or keep CRDs by force. CRDs shipped in a chart's `crds/` folder or marked `helm.sh/resource-policy: keep` stay, the others are deleted on uninstall, together with every resource of their kind in the cluster.
- Manifests that were removed or renamed are cleaned up from the cluster by hand; the scripts don't prune.

#### Versions and Renovate

- Every version is pinned where Renovate can see it:
  - `requested_image_version` and `requested_binary_repo_version` in playbooks;
  - Galaxy requirements files;
  - `package_pip: name==version` and `name==version` items of the `python:` list in execution environment files;
  - `CHART_NAME`, `REPO_URL` and `VERSION` in `deploy-k8s.sh`;
  - Helm values;
  - images in `extra-manifests/` (approved from the Dependency Dashboard);
  - a Docker pre-commit hook's image in its `entry`, with the tag matching the hook's `rev` (Renovate moves both in one PR);
  - a `# renovate: datasource=… depName=…` comment directly above a `VAR=version` line in shell scripts;
  - Terraform's `required_version` and the providers' `version` in `required_providers`, with each project's `.terraform.lock.hcl` committed;
  - a `# renovate: datasource=… depName=…` comment directly above a `name = "version"` line in Terraform files, optionally followed by a `name = "<SHA-256>"` line with that version's checksum, which Renovate updates with it. Ubuntu's cloud images come from the `custom.ubuntu-cloud-images` datasource, named by their simplestreams product (`com.ubuntu.cloud:server:24.04:amd64`).
- A git commit is pinned the same way, with the branch it follows in the comment: `# renovate: datasource=git-refs depName=<repository URL> currentValue=<branch>` above a `VAR=<full commit hash>` line in shell scripts, or above a `<name>_commit: <full commit hash>` variable in a `deploy*.yaml` playbook.
- apt and pipx packages are the exception: they're installed unpinned and get their routine maintenance outside of Renovate, through the hosts' own package management with the maintenance playbooks (`maintenance/update-packages.yaml` and `maintenance/update-pipx-packages.yaml`).
- Test images are the exception too: they build `FROM` a plain tag and are tagged `:testing`, so they only change with their Dockerfile.
  - The bats image, which the Kubernetes render runs in too, is the exception to that: its tools' versions (bats, Prometheus, sops, age, yq, kustomize, helm, kubectl, kubeconform) are Renovate-annotated pins in `_tests/test-images.sh`, passed in as build arguments, separate from the versions the deploy playbooks install on the control host.
- A test that runs an App's image reads it from the App's deploy playbook (its `requested_image_version`) instead of pinning it a second time, so Renovate's bumps reach the test too.
- Only direct dependencies are pinned. What they pull in themselves (Python packages below an execution environment's pins, a chart's subcharts, an image's packages) is resolved at build or install time and may move between builds; such a transitive dependency only gets a pin of its own once it breaks something, with the reason next to it.
- Renovate rules are generic (tag shape, datasource, file type), never specific to one App or image.
- Version bumps are left to Renovate.

#### Documentation

- Every App and category has a README following `_templates/README.layer1.md` (category) or `_templates/README.layer2.md` (App). The structure they give is fixed: chapter names and order, the numbered step sentences, and the tables and steps stay, even when empty. Only the content inside them is edited; information that doesn't fit goes into a row or a paragraph, or the template itself is changed for all READMEs.
- Inventory variable tables use `|Name|Level|Mandatory/Optional|Details|` (the old per-level `|Name|Mandatory/Optional|Details|` tables until their README is converted, see Variables files); Details describe what the value is, never which Apps or playbooks use it.
- A structured variable gets a row of its own, then one dotted row per field, where the field's M/O applies within its parent (`app_entries`, `app_entries.src`, ...). The keys of a dictionary are written as an escaped placeholder (`app_disks.\<label\>.role`), so that GitHub shows `<label>`. The structure is never described in the parent's Details.
- Each variable is documented once at the most generic level it belongs to:
  - user-specific, network-specific and host connection variables in the Ansible README;
  - Docker variables in the Docker README (per-App IPv6 subnets stay with their App);
  - variables shared by a group of Apps in that group's README;
  - App-specific variables, prefixed with the App's name, in every README of an App that uses them.
- Some documented variables are only read inside the private inventory, by other inventory values. They're documented like any other; a variable is only unused when neither the repository nor the inventory references it.
- READMEs never link to or name other READMEs for variables; the "Ansible inventory setup" chapter starts with the fixed generic sentence from the templates instead.
- Lists of playbooks describe what each one achieves conceptually, never its individual steps, files or hosts.
- A bullet holds one note:
  - a list of cases inside a note (modes, places, settings, steps) becomes sub-bullets under a short lead-in;
  - a topic with several notes gets its own sub-header, one level below its chapter, with one bullet per note.
- Commands are shown as run:
  - playbooks with their full path from the repository root through `./common-ansible-run-playbook.sh … --no-check`;
  - Kubernetes deploys as a bare `./deploy-k8s.sh`, run from the folder that holds it (the component's sub-folder for split Apps).
- Running a playbook stays an explicit README step, never hidden inside `deploy-k8s.sh`.

##### Variables files

- A README's inventory variables are declared in a `variables.yaml` next to it; the templates and `kickstart-app-project.sh` start every new App with one (`{}` when it has no variables of its own).
- A README without an "Ansible inventory setup" chapter, or whose chapter has no variable table, has no inventory variables, and no `variables.yaml` either.
- A README with one has a single `|Name|Level|Mandatory/Optional|Details|` table in its "Ansible inventory setup" chapter, under one step saying where the Level column's values usually go. A field's row, below its parent's, leaves the Level empty, as it goes with its parent.
- `_templates/variables-tables.sh` writes that table from the file. The table is never edited by hand; a commit hook checks that it's current.
- Each top-level key is a variable, in the order of its table, declared with:
  - `required`: `true` or `false`, and `required_when`: a condition, shown as `M (<condition>)`;
  - `level`: where it usually goes, `all` (the default), `host` or a group's name; any can be set at another level where needed;
  - `type`: `string`, `int`, `bool`, `list` or `map`;
  - `format`: `ip`, `cidr`, `url`, `domain`, `hostname`, `path` or `email` for strings, `port` for ints;
  - `choices`: the fixed values it can take, and `example`: a value the render tests use as is;
  - `items`: the declaration of a list's items or a map's values;
  - `fields`: the fields of a list's maps or of a map, declared the same way, up to three levels deep, and `key_name`: the placeholder of a dictionary's keys;
  - `description`: the Details column, on one line and without a `|`.
- A key of an App's dictionary is declared as a dotted top-level key (`app.port`): in every other respect it is a variable of its own, with its own owner, `level` and references.
- A variable is declared in full only once, in its owner's file: the App it belongs to, usually the one its name starts with. Every other App that uses it refers to it instead, so its row still shows in that App's README:
  - `from`: the owner's folder, from the repository root;
  - `required` and `required_when`: this App's own;
  - `note`: an optional sentence added to the owner's description, such as what happens when it isn't set.
- `_templates/variables-resolve.sh` fills the references in from their owners, for the table generator and the render tests; a variable declared in full in two files fails the commit hook.
- `_templates/variables.schema.yaml` holds these rules as a JSON Schema, which a commit hook checks every variables file against: unknown or missing keys, and keys that don't fit the type (a `format` of the wrong type, `fields` on a string), fail.

#### Tests

- Each kind of code is tested with its own language's native framework: Bash scripts with bats, Python scripts with pytest, Ansible roles and plugins with Molecule; templates and the playbooks writing them with the render tests. The harness lives in `_tests/`: `run.sh`, `bats/`, `pytest/` (the pytest tests and their image), `render/`, `renovate/`, `schema/` and `molecule/` (the Molecule base config, target image and fixtures); a role's Molecule scenarios live in `automation/ansible/roles/<role>/molecule/<scenario>/`, those of plugins outside a role next to their plugin folder (see Molecule below); the unit tests of an App's PrometheusRules in `<App>/tests/rules/` (see PrometheusRule tests below).
- `_tests/run.sh` runs the test suites in containers. There is no default: every run names its suites, or `--all` for every one of them:
  - `--bats` for the bats tests in `_tests/bats`;
  - `--pytest` for the pytest tests in `_tests/pytest`;
  - `--renovate` for the Renovate extraction checks;
  - `--rules` for promtool's checks of the PrometheusRules and their unit tests;
  - `--terraform` for `terraform fmt -check`, `validate` and `test`, and tflint, of the Terraform projects;
  - `--lint` for ansible-lint in the execution environment and the check that no task passes a secret to a module without `no_log`;
  - `--render` and `--render-k8s` for the render tests below;
  - `--molecule` for the role and plugin scenarios.
- Several suites run in the order given, each of them even when an earlier one failed, and the run fails if any did. `--changed <files>` applies to all of them: each suite selects what the changed files affect (ansible-lint the changed YAML files, and for a changed role file the role and the playbooks that use it), the Renovate fixture check runs only when `renovate.json` or `_tests/renovate/` changed, its repository check when a file that can hold a pin did, and the rule checks only when a PrometheusRule, a rule test or `_tests/test-images.sh` (the promtool pin) did. Test files or role names without `--changed` need a single suite.
- Only Docker and two host tools are needed, yq and jq, which the suites' own scripts call, plus helm for `--renovate`, which reads its image from a chart. The tools under test come in the test images. `--render-k8s`, `--renovate` and `--terraform` (the providers' download) also need the network.
- The pytest image runs the Python and the modules (`_tests/pytest/requirements.txt`) of the hosts that run the Python scripts, synology216's DSM. Renovate leaves `_tests/pytest/` alone: its versions change by hand, with the host's.
- Pytest tests import the script and replace what it reaches outside itself with fakes (`monkeypatch`): the qBittorrent session, Discogs and the answers to its prompts. No test reaches the network.
- Bats tests never touch hosts, the cluster or the real files: each test works in a throwaway copy of the scripts it needs (a temporary folder with an empty `.git` marker), with stub commands on `PATH` that record their calls. The `git` stub only answers `rev-parse --show-toplevel`.
- The textfile collectors' bats tests check every output they read with `promtool check metrics` (`assert_valid_metrics` in `_tests/bats/helpers.bash`): the text format and Prometheus' naming conventions (base units, `_total` for counters, help texts). The bats image (`_tests/bats/Dockerfile`, built locally as `homelab-bats:testing`) adds promtool from the Prometheus image of `--rules`, the static tools the tested scripts call, and the Kubernetes render's tools.
- Every change that adds or changes code comes with tests for that code, where the kinds of test the repository has can cover it: new test cases in the existing suites (a bats test, a test inventory, a Molecule scenario or case, a render or schema fixture, a rule test). A fix comes with a test that fails without it. A known bug can wait as a skipped test that names the reason.
- A new kind of test (a new suite or harness, or a test type the repository doesn't have yet) is a backlog item of its own, not part of the change that needs it.
- The Grafana dashboards (`grafana-dashboards/*.json`) get no tests, bats or other: they are built and checked in Grafana's UI, and saved into the repository from there.
- The test tooling itself (everything in `_tests/`: the harness, the render and convention checks, the stubs) gets no tests: it is checked by hand when it changes, by comparing its results before and after. It is small and changes rarely, and tests of the tests would double the work of every harness change.
- Tests never read a README: no test takes what to check or what to accept from README text or tables. A test may enforce a convention written here, but the rule lives in the test code, accepted exceptions go into an allowlist file with their reason, and per-App data a test needs lives in a data file of its own. Where documentation and test data have to agree, the documentation is generated from the data.
- A new or changed Renovate rule gets a fixture under `_tests/renovate/fixtures`, and `_tests/renovate/expected.tsv` lists exactly what Renovate must extract from them.
- The fixtures only prove the rules work. `--renovate` also runs Renovate's extraction on the repository itself, and fails on any line that looks like a version pin that Renovate doesn't extract from its file (`_tests/renovate/check-coverage.sh`). The pin-like lines are found by rule, not listed, so version bumps change nothing there:
  - image references with a tag or digest, and `requested_image_version` and `requested_binary_repo_version` values;
  - `VERSION=` in `deploy-k8s.sh`, the line under a `# renovate:` annotation, the local charts' `appVersion`;
  - pre-commit `rev:` lines and `?ref=` of remote Kustomize bases;
  - Terraform's `required_version` and the providers' `version` lines.
- The images the tests and the execution environment build locally (`homelab-*`, `ansible-execution-environment`) and placeholders aren't pins. Lines that look like pins but aren't meant to be bumped are listed in `_tests/renovate/not-pins.tsv` with the reason; an entry that no longer matches a line fails the check.
- A new or changed rule of `_templates/variables.schema.yaml` gets a fixture in `_tests/schema/`: a copy of `valid.yaml` that breaks only that rule, named `invalid-<rule>.yaml`. A commit hook, run when the schema or its fixtures change, fails when the schema rejects `valid.yaml` or accepts an invalid one.
- Every test file names what it tests in `# covers:` header lines: paths or patterns from the repository root, where `*` also matches `/`. Keep them honest, as `_tests/run.sh --bats --changed <files>` (and its manual pre-commit hook) picks the tests by them:
  - it runs only the test files that cover the changed files;
  - a change to the harness itself runs all of them;
  - `wrappers.bats` checks only the changed wrappers.
- `_tests/run.sh --bats` alone still runs every test file.
- Every script outside the test code, `_tests/` and the Molecule scenarios (`molecule/`, such as their stand-ins), (a `*.sh` or `*.sh.j2` file, or any other file whose first line is a shebang) has a test file that covers it. Until it has one, `_tests/bats/no-tests.tsv` lists it with the reason. Every `--bats` run fails on a script that is neither, and on an entry that has a test now or isn't a script any more, so the list only shrinks.
- The test suites don't run on commit, to keep commits fast; every change has to pass the suites it affects before it is done.
- They are pre-commit hooks in the manual stage:
  - the covering bats tests when shell files change;
  - the render tests for the Docker Apps and for the Kubernetes Apps whose files changed;
  - the Molecule scenarios of the changed roles, plugins and playbooks, and of the projects whose scenarios, or the playbooks they import, use a changed role;
  - the Renovate checks when `renovate.json` or its fixtures change, and the repository check when a file that can hold a pin does;
  - promtool's rule checks and unit tests when a PrometheusRule, a rule test or `_tests/test-images.sh` changes;
  - the Terraform checks, tests and tflint of the projects whose `.tf`, test or lock files change, and of all of them when `_tests/test-images.sh` does;
  - ansible-lint and the `no_log` check of the changed Ansible files, and of the roles and playbooks they affect.
- To run them:
  - `pre-commit run --hook-stage manual` for the staged files;
  - `pre-commit run --hook-stage manual --all-files` for everything;
  - `pre-commit run --hook-stage manual <hook id>` for one.
- shellcheck (warning level) still runs on every commit.

##### Test levels

- A change is tested at the lowest level that runs the real code; a higher level only adds what the lower ones can't see:
  - the commit hooks and `--lint`, for how files are written;
  - the render tests, for what templates and playbooks produce;
  - bats, for the logic of shell scripts;
  - Molecule, for what changes a host or needs a running service;
  - a check run or a trial deploy by hand, for what only the real hosts show.
- A test checks what the code does, not how its source is written: a property that a test already proves by running the code gets no second check on the code's text.
- Each kind of code has its level:
  - shell scripts, the host scripts under `files/` and `*.sh.j2` templates: bats, rendering a template first;
  - templates, compose files, Helm values, Kustomize Apps and generate playbooks: the render tests;
  - roles and Ansible plugins, in a role or not: Molecule;
  - PrometheusRules: promtool's checks and unit tests;
  - Terraform projects: `terraform test` (`<project>/tests/*.tftest.hcl`) with mocked providers, which runs the configuration without Proxmox. It checks the wiring between resources; what the real API accepts only a plan against it shows.

##### Docker render tests

- `_tests/run.sh --render` renders every Docker App's compose file and config templates against the App's own test inventories, without contacting any host.
- A render runs the App's own playbooks as they are, locally, with `--tags render-test`: only the tasks with that tag run, and each host's files land in a folder of its own, as its `docker_compose_rootdir`.
- The `render-test` tag is for the render tests only: the `docker-compose` role's folder and file tasks carry it, and the render sets the role's `docker_compose_set_owners` and `docker_compose_start_stack` to false, so it writes no owners and never touches the stack. Production code never checks the run's tags, and its variables are named after what they do, never after a test.
- A template task outside the role that the render tests should cover gets the `render-test` tag too; its owner, a restart it notifies and a destination outside `docker_compose_rootdir` become plain play variables with their real defaults, which `_tests/render/render.sh` overrides (no owner, no restart, a folder below the host's).
- Each compose file must pass `docker compose config` and the Docker App rules above, and a full run fails when two Apps share a `container_name` or an App with a `docker-compose.yaml.j2` isn't rendered.
- The rendered config files that are YAML or JSON (by their extension) must parse, and the rendered shell scripts (`*.sh`) must pass shellcheck at warning level, like the static ones on commit.
- A run that prints an Ansible warning fails, as every real run of the playbook would print it too. So a test inventory defines every group its App's plays target, as an empty group (`<group>: {}`) where it has no such host, and a mistyped group in a play's `hosts:` fails.
- `_tests/render/playbooks.tsv` lists other playbooks that write an App's config files, like the dashboards; they run after the App's deploy playbook, and their files are parsed too.
- Accepted deviations go into `_tests/render/allowlist.tsv` with their reason, Apps that need a specific host into `_tests/render/skip.tsv`.
- Values that another task of a playbook fetches or registers at run time (skipped by the tag) get stand-ins in a `tests/runtime.yaml` of the App or of a parent folder, loaded before its test inventories.
- Every App needs a `variables.yaml` next to its README, and renders against its own test inventories, each in a run of its own, so no App or test case sees another's hosts:
  - a test inventory is a fixed Ansible inventory in `<App>/tests/inventories/<name>/hosts.yaml`, one per case: it places hosts in the groups the case needs (a server and its clients, a group a template loops over) and sets the values the case needs, as host or group variables;
  - test inventories are written by hand, like test cases, from what the App's templates and playbooks use, never generated from the declarations;
  - `typical` comes first: the App's usual setup, with realistic values for the variables it uses;
  - a few edge cases follow, each named after the branch, filter or loop it triggers (`ipv6`, `synology-excluded`), setting only what differs from the typical case's purpose;
  - values are realistic but fake: IP addresses from the documentation ranges (`192.0.2.0/24`, `2001:db8::/32`), domains under `example.com`, no real secrets;
  - `_tests/render/base-inventory.yaml` holds the mandatory values of the Ansible, Docker and Kubernetes levels, and is loaded before every test inventory, which can override them;
  - every variable the base or a test inventory sets must be declared in a variables file it can reach (the base: the Ansible, Docker and Kubernetes levels; a test inventory: those and its App's own and its parent folders' files), and a template that reads a variable no inventory sets fails;
  - a test inventory may also set the stand-ins of `_tests/render/facts.yaml` and of the `tests/runtime.yaml` files its App reaches, to vary a fact or a run-time value per case;
  - an App that is both a Docker and a Kubernetes App (a scrape config next to its compose file) shares its test inventories between the two render tests, so its values go into `all: vars:`, which reach the Docker hosts and the Kubernetes side's `localhost` alike;
  - a case with several hosts gives each its own `id` and `ansible_host`, as the base gives every host the same ones;
  - each of the App's playbooks renders on every host it targets there, honouring the role's and the tasks' conditions, and at least one of its plays must target a host;
  - a play on `localhost` (a file generated from the inventory) renders once per case, and reads the case's hosts through `hostvars`;
  - test hosts are named `host01`, `host02`, …, as the run-time stand-ins use those names, and never like a group; a template that reads a host by name gets a host of that name;
  - a group a template loops over exists in every case, empty where the case has no host in it, as the real inventory always has it;
  - an App with a `variables.yaml` needs at least one test inventory, so a missing `typical` case fails the render.
  - a negative case holds an `expected-failure.txt` next to its `hosts.yaml`, with the one message its run must fail with: it passes only when the run fails with that message, and is named after the check it trips (`no-media-server`); the pre-flight `assert` or `fail` task it trips carries the `render-test` tag.

##### Kubernetes render tests

- `_tests/run.sh --render-k8s` does the same for the Kubernetes Apps, with the same test inventories, in a copy of each App's files as they are in the working tree (committed or not, without the ignored private files). It renders, for the Kubernetes version Kubespray's `run-upgrade.sh` installs:
  - the files of every `generate-configuration.yaml`, which runs as it is in the copy, with `--tags render-test`;
  - each Helm or Kustomize App through its own `deploy-k8s.sh --template-output`.
- `kubeconform -strict` then validates the renders and every `extra-manifests` file, with the custom resources' schemas from the CRDs-catalog pinned to one commit.
- The renders and kubeconform run in the bats image (`_tests/bats/Dockerfile`), which has helm, kubectl, kustomize, yq and kubeconform at their pins, GNU findutils for the render's `xargs -L`, git for remote Kustomize bases and upstream clones, and openssl for the certificates a wrapper generates before rendering. Its other tools are BusyBox's, not the control host's GNU ones.
- Each work copy is a real git repository (`git init`), not the bats tests' git stub, so the wrappers find their repository root, kustomize can fetch remote bases, and a wrapper can clone upstream manifests into its copy.
- `_tests/render/check-k8s-conventions.sh` checks the Kubernetes App rules above.
- A Kubernetes App with a generate playbook generates its files once per test inventory, after the base inventory, in a copy of its own, rendered and checked there; its failures are reported under the test inventory's name.
- Negative cases work as in the Docker render tests: a test inventory with an `expected-failure.txt` passes only when its generate run fails with that message, and nothing is rendered from it.
- A generate run that prints an Ansible warning fails, as in the Docker render tests.
- Every play of a generate playbook carries the `render-test` tag, so a run that generates nothing fails; a task or play that reaches a live service (the cluster, an API) carries none, and what it fetches gets a stand-in in the App's `tests/runtime.yaml`.
- A Kubernetes App without one is rendered and checked as it is, once.
- Accepted deviations go into `_tests/render/allowlist-k8s.tsv` with their reason, Apps the harness can't render into `_tests/render/skip-k8s.tsv`; the allowlist names Apps, so it covers an App's test inventories too.
- Symlinks to the internal CA become dummy files in the copy, so the real CA key is never read.
- Charts, the local charts' dependencies and the schemas are cached in `~/.cache/homelab-tests`.

##### PrometheusRule tests

- `_tests/run.sh --rules` runs promtool from the Prometheus image pinned in `_tests/test-images.sh` (`PROMETHEUS_VERSION`). Renovate bumps it on its own, not with the cluster's chart, so it can run ahead of the deployed Prometheus; `check rules` and `test rules` rarely change between minor versions.
- Every PrometheusRule (`extra-manifests/prometheusrule*.yaml`) becomes a plain rule file, its `spec`, and passes `promtool check rules` with all of its lint checks.
- The rules worth proving get unit tests in their App's `tests/rules/<name>.test.yaml`, in promtool's own format (`promtool test rules`): fake series over time, then the alerts expected at given times, or none.
- A test names its rule files by their path from the test file (`../../extra-manifests/<rule>.yaml`), as the suite keeps the tree's layout.
- The fake series carry the label names the real series have after the scrape, read live, and each expected alert lists its full labels and annotations, so an annotation that reads the wrong label fails the test.

##### Molecule

- `_tests/run.sh --molecule [<role or folder>...]` runs every Molecule scenario of the given projects, or of all of them. A project is a folder with a `molecule` folder of scenarios: a role, named by its name, or any other folder (one holding a plugin folder outside a role, or playbooks), named by its path from the repository root.
- Every role in the repository has Molecule scenarios, and so does every folder holding a plugin folder (`*_plugins`) outside a role: `_tests/molecule/molecule.sh` fails before running any when one, tracked or new, has no `molecule` folder. Vendored roles are ignored by git, so they need none.
- Plugins outside a role get their scenarios next to their plugin folder, in `<folder>/molecule/<scenario>/`, one scenario per plugin file, named after it (the callback plugins of `automation/ansible/callback_plugins/` in `automation/ansible/molecule/`).
- A playbook outside a role that works on a host's files gets its scenarios next to it, in `<folder>/molecule/<scenario>/`, one per starting state of the host (no files yet, files of an earlier run, ...). Their converge imports the playbook as it is (`import_playbook: ../../<playbook>.yaml`), the groups its plays target come from the scenario's `provisioner.inventory`, and prepare puts what the playbook reads from the cluster or host (a CA) at its real paths. With `--changed`, a changed playbook selects the scenarios that import it.
- An App's scenarios are its own: no scenario, playbook or fixture is shared across Apps, only the harness in `_tests/molecule/`. So an App folder can be moved or removed together with its tests, and a change to one App's tests never breaks another's.
- A playbook with an undeploy counterpart tests it in the same scenario: verify checks the deploy, then side_effect runs the undeploy and checks that nothing is left. Molecule's default order runs side_effect before verify; this one keeps the deploy and the undeploy on one target, instead of a second scenario that would deploy again.
- Every scenario that converges a target runs check mode twice, as every real run starts with `--check --diff`: a `check` step on the prepared target before `converge`, and another on the deployed target after `idempotence`. A role with a check-mode scenario of its own, which asserts that every case reports a change, skips the first.
- `_tests/run.sh` runs Molecule with `--quiet`, compact like the other suites: Ansible's ok and skipped hosts are left out, changed and failed tasks, warnings and the recaps stay. `_tests/molecule/molecule.sh` run on its own shows everything unless given `--quiet`.
- Molecule runs inside the execution environment, so tests and deploys share one ansible-core and one set of collections, and it drives the host's Docker through the mounted socket.
- The scenarios run with the repository's `ansible.cfg`, like a real run, and connect as a normal user with passwordless sudo, like the hosts: a scenario's plays use `become` where the role's callers do, and setup or checks that need root use it too.
- A scenario run that prints an Ansible warning fails, as in the render tests.
- `--keep` runs the scenarios one by one without removing their target and stops at the first failed one, so its target can be inspected; the next run removes it.
- Scenarios are Ansible-only (prepare, converge, verify). They share the base config `_tests/molecule/config.yml`, which `-c` passes:
  - the targets;
  - the `docker_api` connection, as the execution environment has no docker CLI;
  - the roles path and pipelining;
  - lean create and destroy playbooks of its own (`_tests/molecule/create.yml`, `destroy.yml`), as the driver's poll with a 5-second delay and run steps the tests don't use.
- Each scenario runs on one target, with the OS of the hosts its plays target:
  - Ubuntu 24.04, the OS most hosts run, built from `_tests/molecule/Dockerfile` as `homelab-molecule:testing`;
  - Debian 12 for the scenarios whose plays target only Debian hosts (`openmediavault`, `proxmox`), built from the same stage on another base image as `homelab-molecule-debian:testing`. Such a scenario names this platform in its own `molecule.yml`, and the runner builds the image only when a selected scenario uses it;
  - the Synologys' DSM and Debian releases other than 12 are left untested on purpose, to keep to two images.
- An image is rebuilt only when the Dockerfile changes, and the replaced image is removed.
- The targets boot systemd without `privileged`: they share the host's cgroup namespace with `/sys/fs/cgroup` mounted read-write, and tmpfs on `/run`, `/run/lock` and `/tmp`.
- The targets have what every host has: D-Bus, iproute2 (for Ansible's network facts), Python's requests (for the community.docker modules) and the package lists. They match the hosts where Ansible would warn otherwise: they use the inventory's `ansible_python_interpreter` (`/usr/bin/python3`), and the deploying user's and root's Ansible temporary folders exist, as on a host after its first run.
- A scenario that only tests code running on the controller, like a filter or callback plugin, needs no target: it uses Molecule's unmanaged `default` driver and runs only its verify playbook against localhost, with the cases as an `assert` loop. A callback plugin's scenario runs a fixture playbook with `ansible-playbook` and checks its output.
- Roles that deploy with Docker run on a second target, `homelab-molecule-docker:testing`, from the Dockerfile's `docker` stage (docker-ce from Docker's repository, like the hosts). It needs `privileged`, as Docker can't set up container networking without it, a private cgroup namespace, and tmpfs for Docker's storage, which can't sit on the target's overlay. Each such scenario names this platform in its own `molecule.yml`, and the runner builds the image only when a selected role uses it.
- A playbook that installs the distribution's packages installs them from its mirrors during the run, as on the hosts; a network failure fails the run, which is then rerun. Nothing else is downloaded:
  - the prepare step builds fake binaries, archives, packages, Python wheels and a busybox image on each target and serves them on its localhost (`_tests/molecule/*-fixtures.yml`);
  - the scenarios of the package roles remove the distribution's APT sources first, to see only their fixture repositories;
  - the `hosts` scenario answers its DNS lookups with a stub server on the target, and the `rest-api` scenario calls a mock API there.
- A scenario whose playbook needs what only `privileged` grants runs on a privileged target, which has its own mount and network namespaces, so the host stays untouched. Each such scenario names the platform in its own `molecule.yml`, with the reason:
  - mounts;
  - services that keep `CAP_SYS_ADMIN`, like systemd-resolved;
  - files Docker bind-mounts into every container (`/etc/hosts`), which prepare unmounts to leave a plain file as on a host.
- Kernel settings that aren't namespaced, like most sysctls and the clock (so no NTP service runs on a target), get no Molecule test: a container sets them only when privileged, and then on the control host's own kernel. The same goes for `/etc/resolv.conf`, which Docker bind-mounts and its own DNS needs. They wait for VM tests on a CI; until then, the check runs on the hosts cover them.

#### Adding a new App

- `kickstart-app-project.sh` creates the folder of a new App from the `_templates` folder, for the chosen deployment type (binary, Docker Compose, or Kubernetes with Helm, Kustomize, Kompose or TrueCharts).
- It needs `curl`, `jq` and `yq` from the control host prerequisites.
- It can start from the upstream project's docker-compose file: it converts it into the matching templates, fills in the README links and the latest released version, and turns the sensitive environment variables into inventory variables, declared in the App's `variables.yaml` (their descriptions left to fill in) and so in its README table.
- For a new Docker App, the run reminds to write its test inventories by hand.
- It does about 90% of the work; the rest is always finished by hand, and the end of the run lists every placeholder still to fill in. Re-running it over an existing App folder overwrites the generated files (it asks first, defaulting to yes), which is handy while working on the script itself.
- The `<UPPER_CASE>` markers in `_templates`, such as `<HELM_REPO_URL>`, are deliberate reminders of how a setting is written; they stay in the templates.

#### Repository-wide helper

- Some configurations depend on the list of all Apps, such as the reverse proxy, the local DNS entries, the dashboard and the uptime monitoring. Whenever an App is added or removed, run `update-homelab-config.sh` from the repository root, which regenerates and redeploys all of these in one go.
  - It runs each of their playbooks (its `PLAYBOOKS` list) through `common-ansible-run-playbook.sh`, passing its options on to every run, then re-encrypts every private file whose content changed with `sops.sh --reencrypt-all`, passing `--quiet` on to it too.
  - Then it redeploys the Kubernetes Apps among them (its `KUBERNETES_APPS` list) with their `deploy-k8s.sh`, passing `--quiet` on to them too.
  - If any playbook or the re-encryption fails, the others still run, but no Kubernetes App is redeployed; a failed Kubernetes deploy doesn't stop the others either, and the first failure's exit code is passed on.

#### Linting

- Pre-commit hooks run on every commit: file hygiene (whitespace, line endings, large files, executable scripts), YAML and Markdown linting, two spell checkers, secret detection, the check that the SOPS-encrypted files are up-to-date, the check that a `ca.key` is only committed as a symlink, the check of the variables files against their schema (and of the schema against its fixtures), and the check that the README variable tables match their `variables.yaml`.
- The secret detection (gitleaks) skips `_tests/` (`.gitleaks.toml`), as the test fixtures hold fake secrets only; a real secret never goes there.
- `_tests/run.sh --lint` lints the Ansible code in the execution environment; with `--changed <files>`, only what they affect (see the Tests chapter).

# Homelab Overview dashboard

One page with the state of every host, whether it runs Docker or Kubernetes: alerts, updates, CPU, temperature, memory, disk health, disk space and network traffic.

The dashboard itself is `HomelabOverview.json`; this file explains what it shows and why it is built the way it is.

## Settings

- Time range: the last 6 hours, refreshed every minute, in the browser's time zone.
- A `datasource` variable: the Prometheus data source every panel queries, `prometheus` by default, so the dashboard can be pointed at another Prometheus. The alert list keeps its own data source setting, which takes a name, not a variable.
- A hidden `node` variable holds every Kubernetes node, for the repeated node panels.
- A hidden `host` variable holds every host that reports container metrics, for the repeated Docker host panels.
- Per-host panels are titled with the host's Ansible inventory name (the `host` label), the same name the legends and the uptime circles show.
- Legends are hidden, except on the Firing Alerts graph: the panels stay compact, and the tooltip lists every series when hovering.
- Query line breaks are plain `\n`, not the `\r\n` Grafana keeps for queries typed on Windows.
- No links to other dashboards and no collapsed rows: the page is the overview, and every row stays open.
- Shared crosshair: hovering a time series draws a line at the same moment on all of them, so a spike can be lined up across panels; each panel's tooltip still shows only when hovered.

## Data sources

All panels query Prometheus. The `host` label carries the Ansible inventory host name everywhere.

|Job or source|What it provides|Hosts|
|-------------|----------------|-----|
|`node-exporter`|Host CPU, temperatures, memory, file systems and network|The `docker`, `proxmox` and `kubernetes` groups|
|pkg-exporter, through node-exporter's textfile collector|Pending package updates and the reboot flag|The `linux-selfmanaged` group|
|`<host>-metrics`|Container metrics (cAdvisor), collected by Alloy on the host; Alloy collects no host metrics, so `node_*` comes from node-exporter only|The `docker` group, except the `external` hosts|
|`cadvisor`|Container metrics|The `external` group|
|`windows-exporter`|CPU, disk and network|The `windows` group|
|`kubelet`, `kube-state-metrics` and the chart's recording rules|Pod CPU and memory, node capacity, requests and limits, PVC usage|The `kubernetes` group|
|smartctl-exporter|S.M.A.R.T. attributes|The `smart` group|
|Rook-Ceph|Ceph cluster capacity|The `kubernetes` group|
|wan-flows-exporter, through node-exporter's textfile collector|IPv4 connections towards the internet|The `home` group, except `proxmox`|
|`ALERTS` and Prometheus' own metrics|Alert states, targets and rules|-|

## Annotations

- Reboots: an orange marker on every time series at the moment a host booted, labelled with the host, Linux and Windows. It explains gaps and jumps in the graphs.

## Panels

### Status row

The Status row has two lines: the hosts' uptime and the UPSes, then the Proxmox hosts' and the Kubernetes nodes' uptime side by side.

- Each line holds about ten hosts and the panels' widths follow their host counts, so the circles come out the same size on both lines.

- It shows no other status: a node that isn't Ready, Ceph health, pod restarts, unavailable workloads and failing Gatus endpoints all raise alerts, which the Alerts row shows.

#### Hosts uptime (days)

The whole days since the last boot of every host outside the Kubernetes cluster and Proxmox, Linux and Windows: one green circle per host with the days inside (0 on its first day) and the host name outside, or an empty circle with a red "Down" when its exporter doesn't answer.

- Only up/down and uptime are shown here: everything else about a host has its own panel below, and its problems raise alerts in the Alerts row.
- The circle is a gauge whose range ends at 0, so every running host fills it whatever its uptime: the color says up or down, the number says how long.

#### UPS battery time left

One circle per UPS, labelled with the host it is attached to, with the battery time left inside. The circle's color shows the state:

|Color|State|UPS status flags|
|-----|-----|----------------|
|Green|Online|`OL`|
|Blue|Charging|`CHRG`|
|Orange|On battery, draining|`OB` or `DISCHRG`|
|Red|Battery failing|`LB`, `RB`, `OFF` or `FSD`|

- When several flags are set, the worst state wins.
- The label holds only the host: the state would overflow the circle's width, and the color already shows it.
- The circle is always full, like the uptime circles: the UPSes' runtimes differ too much (minutes against hours) for a shared scale, so the number tells the time and the color the state.

#### Proxmox hosts uptime (days)

The same for the Proxmox hosts.

- Only up/down and uptime are shown here: everything else about a host has its own panel below, and its problems raise alerts in the Alerts row.
- The circle is a gauge whose range ends at 0, so every running host fills it whatever its uptime: the color says up or down, the number says how long.

#### K8s nodes uptime (days)

The same for the Kubernetes nodes.

- Only up/down and uptime are shown here: everything else about a host has its own panel below, and its problems raise alerts in the Alerts row.
- The circle is a gauge whose range ends at 0, so every running host fills it whatever its uptime: the color says up or down, the number says how long.

### Alerts row

The left side holds three rows of two single-number tiles: targets up and down, alert rules loaded and failed, alerts firing and pending. The alert list fills the right side.

#### Targets Up

The number of scrape targets that are up.

#### Targets Down

The number of scrape targets that are down, red from the first one.

- Shown next to the targets up, as the total alone says nothing about health.

#### Alert Rules

The number of rules loaded, alert and recording rules together.

#### Alert Rules Failed

The rule evaluations that failed in the time range, red from the first one.

- Shown next to the rule count, as the count alone says nothing about health: a rule that fails to evaluate is an alert that can never fire.

#### Alerts Firing

The number of firing alerts now.

- `Watchdog` and `InfoInhibitor` are left out: they are helper alerts, not problems. `Watchdog` always fires, to prove the alerting pipeline works; `InfoInhibitor` fires whenever an info alert does, to silence info alerts.
- A history count of the same alerts was dropped: it only repeated the current number, and the Firing Alerts graph shows the history.

#### Alerts Pending

The number of pending alerts now.

- `Watchdog` and `InfoInhibitor` are left out: they are helper alerts, not problems. `Watchdog` always fires, to prove the alerting pipeline works; `InfoInhibitor` fires whenever an info alert does, to silence info alerts.
- A history count of the same alerts was dropped: it only repeated the current number.

#### Alert list

The firing and pending alerts, firing ones first.

- Sorted by importance, not by name, so firing alerts are always on top, and it lists up to 100 alerts, so a busy week isn't cut off.
- `Watchdog` and `InfoInhibitor` are left out: they are helper alerts, not problems. `Watchdog` always fires, to prove the alerting pipeline works; `InfoInhibitor` fires whenever an info alert does, to silence info alerts.

#### Firing Alerts

The firing alerts over time, per alert name.

- `Watchdog` and `InfoInhibitor` are left out: they are helper alerts, not problems. `Watchdog` always fires, to prove the alerting pipeline works; `InfoInhibitor` fires whenever an info alert does, to silence info alerts.

### Hosts row

#### Upgradeable packages

Pending package updates per host.

- Shown on purpose, as a signal to act on by hand: hosts are updated with Ansible through Semaphore UI. Nothing updates a host automatically.
- Yellow from the first pending update, red above 10, where the `UpdatesPending` alert fires.
- The Kubernetes hosts are left out on purpose: they are updated together with the Kubernetes version uplift through Kubespray, so their pending updates aren't acted on one by one.

#### Reboot Required?

Whether a host waits for a reboot.

- Shown on purpose, as a signal to act on by hand: hosts are rebooted by hand. Nothing reboots a host automatically.
- The Kubernetes hosts are left out on purpose: they are rebooted together with the Kubernetes version uplift through Kubespray.

### CPU row

#### Overall CPU Utilization (Hottest core)

The busiest core of each host, Linux and Windows.

- It adds up the busy time of each core and then takes the busiest core per host. Taking the maximum of single modes would show the busiest mode instead, and understate a core that is busy in several modes.
- On Linux, `iowait` and `steal` don't count as busy: the core waits for storage or for the hypervisor, and does no work of its own. High iowait has an alert of its own.
- On Windows, every mode except `idle` counts as busy: the exporter's modes add up to 100% per core, so nothing is counted twice.

#### CPU Temperatures (Max)

The CPU temperature of each Linux host: its hottest core sensor (Intel `coretemp`, AMD `k10temp`), or the SoC sensor on the Raspberry Pis. Yellow from 70 °C, red from 80 °C.

- Only the CPU is shown: the hottest of all sensors mixed in NVMe drives and chipsets (one host showed its NVMe drive), and disk temperatures stay out on purpose.
- The Raspberry Pis' CPU sensor is the first thermal zone; on the x86 hosts that zone can be the chipset, so it is only used where there is no core sensor.
- Red starts at 80 °C, where the Raspberry Pis begin to throttle; Intel CPUs throttle later, so for them it is an early warning.
- The Windows PC isn't shown: windows-exporter only reads the ACPI thermal zones, board sensors far below the CPU (about 30 °C against the CPU's 71 °C), and it has no CPU temperature.
- It is the only temperature panel; disk temperatures aren't shown anywhere, on purpose.

#### Docker host CPU panels

One panel per Docker host, titled with the host: CPU per container in cores, stacked, with the host's core count as the ceiling and the host's used CPU as a line.

- The used CPU line comes from node-exporter, with the busy modes of the hottest-core panel (without idle, iowait and steal): the gap between it and the stack is CPU used outside the containers.

- The panel is repeated per host by the hidden `host` variable (every host that reports container metrics), so a new Docker host gets its panel by itself.

#### Kubernetes node CPU panels

One panel per Kubernetes node, titled `<node> CPU`: CPU per namespace, with the node's capacity and allocatable CPU, and the sum of requests.

- The ceiling is allocatable (solid line), not capacity (dotted line): allocatable is what is left after the system reservations, and the scheduler places pods against it. The gap between the two is the system reservation.
- The sum of requests is the dashed line, so it can't be mistaken for a ceiling.
- The sum of limits isn't shown: limits may add up to several times the node by design, and their line squashed the usage into the bottom of the panel.
- The panel is repeated per node by the hidden `node` variable (every node kube-state-metrics knows), so new or renamed nodes get their panels by themselves.

### Memory row

#### Memory Utilization

The used memory of every host, Linux and Windows, one line per host.

- Used memory is total minus available memory. Available memory counts the cache and buffers the kernel can reclaim, so the line shows real memory pressure, not the pages that are merely occupied. synology216's kernel has no `MemAvailable`, so free, cached and buffer memory stand in.
- The Proxmox hosts are included, but their value counts the memory reserved for their VMs as used, whether or not the VMs use it; the VMs' own usage shows on their own lines.
- New hosts appear by themselves, so it also covers the hosts without a per-host memory panel.

#### Docker host memory panels

One panel per Docker host, titled with the host: memory per container (RSS), stacked, with the host's total and used memory.

- The stack uses each container's RSS, its own process memory, which is the same kind of memory as the used memory line, so the stack stays under it and the gap is memory used outside the containers. The working set would include active file cache, which the used memory counts as available, so its stack could rise above the line.

- The panel is repeated per host by the hidden `host` variable (every host that reports container metrics), so a new Docker host gets its panel by itself.
- Used memory is total minus available memory, from node-exporter. synology216's kernel has no `MemAvailable`, so free, cached and buffer memory stand in, built into the query.

#### Kubernetes node Memory panels

One panel per Kubernetes node, titled `<node> Memory`: memory per namespace, with the node's capacity and allocatable memory, and the sum of requests.

- The ceiling is allocatable (solid line), not capacity (dotted line): allocatable is what is left after the system reservations, and the scheduler places pods against it. The gap between the two is the system reservation.
- The sum of requests is the dashed line, so it can't be mistaken for a ceiling.
- The sum of limits isn't shown: limits may add up to several times the node by design, and their line squashed the usage into the bottom of the panel.
- The panel is repeated per node by the hidden `node` variable (every node kube-state-metrics knows), so new or renamed nodes get their panels by themselves.

### S.M.A.R.T. row

#### S.M.A.R.T. HDD Error count

One health number per hard disk: the sum of its failure counters, plus 1000 when its overall S.M.A.R.T. verdict isn't PASSED.

- Each drive gets one compact number, so its health can be read at a glance. Disk temperatures stay out on purpose.
- Only the counters that mean failure are added up: `Reallocated_Sector_Ct`, `Current_Pending_Sector`, `Offline_Uncorrectable`, `Reported_Uncorrect` and `UDMA_CRC_Error_Count`. Other raw values are vendor-specific (some vendors encode error rates as huge raw numbers), so they would turn a healthy disk red.
- Hard disks are told apart by a rotation rate above zero, not by host, so a new hard disk on any host shows up by itself.
- Failing disks are shown on purpose, as a signal to act on by hand.

#### S.M.A.R.T. SSD %left

The remaining life of every SSD, SATA and NVMe.

- Each drive gets one compact number, so its health can be read at a glance. Disk temperatures stay out on purpose.
- NVMe drives report their life as `percentage_used`.
- SATA SSDs report it with the normalized value of a vendor-specific wear attribute: `Wear_Leveling_Count`, `SSD_Life_Left`, `Percent_Lifetime_Remain` or `Media_Wearout_Indicator`. The normalized value counts down from 100 on most vendors; the raw value doesn't.
- Phison-based drives (smartctl's model family `Phison Driven ...`) are the exception: their normalized values stay at 100, and the raw `SSD_Life_Left` is the percentage left, which matches their erase counts. Their life comes from that raw value.

### Disks row

#### Disk space occupancy% for other systems

Used space of the root and data file systems of the hosts outside Kubernetes and its Proxmox cluster, and the Windows `C:` drive.

- omv's mergerfs branch disks are shown, not the pool they form, and they run nearly full by design: the media pool's size is managed by hand, so it has no alert either.
- Bars are labelled `host@mountpoint`; the Windows drive has no mount point, so its volume (`C:`) stands in.
- Each host is in one disk panel only. proxmox-nas runs Proxmox but serves as a NAS, outside the Kubernetes cluster, so it is shown here.

- Network, temporary, boot and FUSE file systems are skipped, and only the root and data mount points are shown.

#### Disk space occupancy% for K8s PVCs

Used space of every Kubernetes PVC.

#### Disk space occupancy% for K8s and its Proxmox cluster

Used space of the Kubernetes hosts, the Proxmox cluster hosts they run on, and the Ceph cluster.

- Network, temporary, boot and FUSE file systems are skipped, and only the root and data mount points are shown.

### Network Traffic row

#### Network Traffic

Receive and transmit rate per host, Linux and Windows.

- Virtual interfaces (loopback, Docker, Kubernetes, bridges, tunnels) are skipped, so traffic is counted on the physical interface only.
- The Kubernetes and Proxmox hosts are left out on purpose: the cluster's traffic is shown per namespace in the K8s networking panels, and nothing heavy on traffic runs directly on the Proxmox hosts.

#### Docker host network panels

One panel per Docker host, titled with the host: receive and transmit rate per container.

- The panel is repeated per host by the hidden `host` variable (every host that reports container metrics), so a new Docker host gets its panel by itself.
- Containers with `network_mode: host` have no network interfaces of their own: cAdvisor reports the host's whole interfaces for each of them, so every such container shows the host's total traffic and the stacked graph counts it once per container. They are deliberately left in; read a host-network container's line as the host's traffic, not its own.

#### K8s system networking

Receive and transmit rate of the system namespaces:

- `kube-system`
- `metallb-system`
- `rook-ceph`
- `projectcontour`
- `cnpg-system`
- `monitoring`
- `default`
- `cert-manager`
- `external-dns`

The list is hardcoded in the panel's queries, and in the K8s app networking panel's, which shows every other namespace.

- The namespaces are split into system and app namespaces, so App traffic isn't buried under the cluster's own.
- Pods on the host network are left out: each reports its node's whole interface, so they would count the node's traffic many times. Their own traffic (the control plane, MetalLB speakers, node-exporter, ...) isn't shown.

#### K8s app networking

Receive and transmit rate of every other namespace.

- `helm-exporter`, `k8s-ephemeral-storage-metrics`, `x509-certificate-exporter` and `seaweedfs` count as App traffic on purpose, though they serve the cluster.
- The namespaces are split into system and app namespaces, so App traffic isn't buried under the cluster's own.
- Pods on the host network are left out: each reports its node's whole interface, so they would count the node's traffic many times. Their own traffic (the control plane, MetalLB speakers, node-exporter, ...) isn't shown.

#### Traffic per hour / per day

Bytes sent and received per host, per hour and per day.

- Each bar is labelled with the start of its period, and the last bar is the current period so far: the queries look forward (`offset -1h` / `offset -1d`), as a plain `increase` would label each bar with the end of its period and never show the current one.
- Days run from midnight to midnight UTC, as Grafana aligns the day steps to UTC.
- Virtual interfaces (loopback, Docker, Kubernetes, bridges, tunnels) are skipped, so traffic is counted on the physical interface only.
- The Kubernetes and Proxmox hosts are left out on purpose: the cluster's traffic is shown per namespace in the K8s networking panels, and nothing heavy on traffic runs directly on the Proxmox hosts.

#### IPv4 flows to the internet

The connections each host tracks towards public IPv4 addresses, stacked per host.

- Stacked, so the top line is the whole LAN's count: every new IPv4 connection takes one of the uplink's carrier-grade NAT sessions for minutes, and too many make the carrier reject new connections for every host.
- All TCP states and UDP count, a closed connection in `TIME_WAIT` included: the carrier keeps its session for a while after the close too.
- The Kubernetes nodes are included, unlike in the traffic panels: their pods open their own connections, and each node tracks its pods' connections itself.
- Devices outside the inventory (phones, laptops) aren't counted, and neither are the Proxmox hosts, which track no connections.

# Version checkers & updaters

It is best to keep track of the image versions of containers and helm charts in order to update them regularly, even automatically.

However, a Renovate + GitOps way is the better way instead:

- It can watch not only images, but helm charts and more
- It can be extensible with custom managers for custom files
- It is based also on a human review, but also possible to auto-merge minor changes
- It requires everything to be in git, but that is already the case here

## Requirements

- Possibility to just show the required updates but not necessarily auto-update the images
- Ability to handle remote hosts
- No need to open up the docker-socket at all (agent-based)
- Free and Open source, preferably 0$ cost
- Should handle all kinds of tags: semantic versions, latest, date-driven

## Contenders

- [Watchtower](https://github.com/containrrr/watchtower) - One of the earliest solutions for this problem, but seems abandoned, since 2023
  - A newer version is forked [by Nicholas Fedor](https://github.com/nicholas-fedor/watchtower)
  - Another fork [by Beatkind](https://github.com/beatkind/watchtower)
- [What's up Docker](https://getwud.github.io/wud/#/) - For multi-host setups, one requires to open up the docker socket on the particular host or use a socket-proxy. Not really progressing fast nowadays.
  - [DryDock](https://drydock.codeswhat.com/) - A very interesting fork, with rapid AI development, many new features and bugfixes, where WUD is just slow in development.
- [Docker Image Update Notifier (DIUN)](https://crazymax.dev/diun/) - Command line only, no dashboard
  - [Diun Dash](https://github.com/orkaa/diun-dash) - Adds a multi-DIUN host dashboard, quite abandoned
- [Tugtainer](https://github.com/Quenary/tugtainer) - Multi-host support. But seems to only handle "latest" tags.
- [Hoister](https://github.com/HerrMuellerluedenscheid/hoister)
- [Dockcheck](https://github.com/mag37/dockcheck) - CLI only
- [Slackwatch](https://github.com/devclef/slackwatch)
- [Docking Station](https://github.com/LooLzzz/docking-station)
- [Dockwatch](https://github.com/Notifiarr/dockwatch)
- [Komodo](https://komo.do/) - Should also work, but for me it is not. Maybe because I am not managing my docker-compose files with it
- [Renovate Bot](https://docs.renovatebot.com/) - A very modern way to handle this via CI/CD automation and Infra as Code (IaC)
- [Argus](https://github.com/release-argus/Argus) - A whole release-notification system
- [Cup](https://cup.sergi0g.dev/docs) - Very lightweight, with dashboard and remote host abilities. No Kubernetes support sadly (yet).
- [Cupdate](https://github.com/AlexGustafsson/cupdate) - For Kubernetes or docker hosts
- [Jetstack Version Checker](https://github.com/jetstack/version-checker) - Expose the versions discovered as metrics, so a Grafana dashboard can be built around them.
- [Keel](https://keel.sh/) - Kubernetes Operator to automate Helm, DaemonSet, StatefulSet & Deployment updates. Quite in development.

## Usage

### Ansible inventory setup

Variables that are shared more widely than this group of Apps are not listed here, but in the more generic README files higher up in the folder structure. Only the variables shared by the Apps of this group are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|

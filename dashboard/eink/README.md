# E-ink Dashboard

A server that renders dashboard screens for e-paper displays, such as TRMNL devices: the screens refresh on their own, on a low-power display that stays readable without a backlight.

## Requirements

- Free and Open source, preferably 0$ cost

## Contenders

- [LaraPaper](https://github.com/usetrmnl/larapaper) - A self-hosted TRMNL server (BYOS) in Laravel: it serves screens to TRMNL and other e-paper devices, with playlists, community recipes and local plugins.

## Usage

### Ansible inventory setup

Variables that are shared more widely than this group of Apps are not listed here, but in the more generic README files higher up in the folder structure. Only the variables shared by the Apps of this group are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|

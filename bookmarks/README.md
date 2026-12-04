# Bookmarks & save-for-later apps

These kind of apps help you to organize bookmarks outside of your browser, and most of them provide a way to extract the websites offline, to preserve it locally.

## Requirements

- Give some ability to better organize my bookmarks in a centralized place, preferably something that is app-agnostic
- Browser extension to add bookmarks directly from the browser (save and load also)
- Import/Export
- Video preview thumbnails

## Contenders

- [Linkding](https://linkding.link/) - Self-hosted bookmark manager that is designed be to be minimal, fast, and easy to set up using Docker.
  - [Linkding injector](https://github.com/Fivefold/linkding-injector) - A Browser extension to add linkding bookmarks into the Google searches as an extra
- [Karakeep (ex Hoarder)](https://karakeep.app/) - Quickly save links, notes, and images and karakeep will automatically tag them for you using AI for faster retrieval.
  - [Hoarder pipette](https://github.com/DanSnow/hoarder-pipette) - Same as Linkding injector but for Karakeep
- [Shiori](https://github.com/go-shiori/shiori) - Simple bookmark manager built with Go
- [Linkwarden](https://linkwarden.app/) - Self-hosted collaborative bookmark manager to collect, read, annotate, and fully preserve what matters, all in one place.
  - [Linkwarden viewer](https://github.com/Tidone/linkwarden-viewer) - Ability to browse the Linkwarden datastructure in the browser
- [Wallabag](https://wallabag.org) - Save and classify articles.
- [Readeck](https://readeck.org/en/) - Saves webpages locally. Version controlled in Codeberg, not GitHub. It is a "one-man-show"

## Usage

### Ansible inventory setup

Variables that are shared more widely than this group of Apps are not listed here, but in the more generic README files higher up in the folder structure. Only the variables shared by the Apps of this group are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|

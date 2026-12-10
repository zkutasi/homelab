# Beets

music library manager and MusicBrainz tagger

- [Official site](https://beets.io)
- [Source repository](https://github.com/beetbox/beets)
- [Documentation](https://beets.readthedocs.io/en/stable/)
- [Image repo](https://hub.docker.com/r/linuxserver/beets)
- ~~Other sites~~

## The setup

Beets runs in a docker container and is configured specifically to modify existing files: it does not move or copy, like the usual process advises. Used mainly for retagging purposes, when the tags are not suitable for Emby to represent the Album or Compilation just right.

The used plugins are:

- Deezer - Deezer API for tagging
- Discogs - Discogs API for tagging
- Edit - Edit tags with a text editor
- FromFilename - Tag based on the filename
- Info - A new command to get information of tags in the files themselves
- Spotify - Spotify API for tagging
- Unimported - A new command to list unimported files
- Web - Used only because the used docker image requires it

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |beets.port|all|M|The host port of the Beets web UI|
    |discogs.user_token|all|M|The API token of the user's Discogs account|
    |mounts.music|host|M|The folders to mount into the container for music. Unlike the `to` row says, Beets mounts each folder at its `to` as is, not under a music folder, so `to` is an absolute path here, usually the same as `from`: Beets's library database stores the tracks' absolute paths, so these mount points must not change. Beets imports into the first one|
    |mounts.music.from||M|The folder on the host|
    |mounts.music.to||M|Where the folder appears inside the container, under its music folder (e.g. `library`)|

### Deploy the app

```bash
./common-ansible-run-playbook.sh --playbook media/music/beets/deploy-beets.yaml --no-check
```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

Import some new music:

```bash
docker exec -ti beets beet import FOLDER_TO_IMPORT
```

## Notable comments

- Some plugins were dropped from usage
  - beatport - It does not seem to work, as a new V4 API was created and the code still uses the V3
  - fetchart - Seems versatile, but I want full control which picture is downloaded and when

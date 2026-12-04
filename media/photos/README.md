# Photos

Apps to replace Google photos.

## Requirements

- Free and Open source, preferably 0$ cost
- Handles folders as is, does not modify the source pictures
- Face recognition, tagging
- Timeline view, map view, albums

## Contenders

A good comprehensive collection of such apps can be found [on this comparison GitHub page](https://github.com/meichthys/foss_photo_libraries).

- [Chevereto](https://chevereto.com/) - Viewing, categorization, tagging, albums. Pretty basic stuff only. No map view. No android app.
- [Damselfly](https://github.com/Webreaper/Damselfly) - AI/ML image recognition, tagging, geolocation, complex filtering. The interface seems a bit dated.
- [Ente](https://ente.io/) - Facial recognition, albums, e2e encryption of photos (!), and tons of other features. The stack is complicated with PostgreSQL and Minio as well as the Ente container (Museum is the Server and Web is the UI) are required.
- [HomeGallery](https://home-gallery.org/) - Face recognition, geolocation, tagging, similar images, query language, map view, etc... Handles 100k images no problem. The interface is fast, but not as intuitive as the modern apps. No existing folder handling.
- [Immich](https://immich.app/) - The most loved app out there for this. 1:1 copy of the feel of Google Photos (timeline, endless scrolling, etc), with extra features like map view. Development is at break-neck speeds, expect non-compatible changes often.
- [LibrePhotos](https://github.com/LibrePhotos/librephotos) - Face and object recognition, timeline view, album generation, reverse geocoding, advanced filtering. Development quite weird, many-many issues open for years now, not many new issues reported. Demo instance has no photos loaded.
- [Lychee](https://lycheeorg.dev/) - Beautiful and simple image viewer, has no extra features, just view images. No existing folder handling (everything is lumped together with random filenames?). Missing face recognition. Very infant project with lots of missing things.
- [PhotoPrism](https://www.photoprism.app/) - Another big contender. Search filters, maps, face recognition, auto-classification. No real mobile app, just 3rd party ones.
- [PhotoView](https://photoview.github.io/) - Timeline view, albums, map view, face recognition. And that's it. Simple app.
- [Piwigo](https://piwigo.org/) - Categorize, tag and handle 100k photos with ease. Does not feel like a modern app, more like those photo-sites where you look at tiny pictures with left/right arrows and lots of ads on the border.

## Usage

### Ansible inventory setup

Variables that are shared more widely than this group of Apps are not listed here, but in the more generic README files higher up in the folder structure. Only the variables shared by the Apps of this group are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |photos_mounts|host|O|The input/original photos folders, a list to mount into the container|
    |photos_mounts.from||M|The folder on the host|
    |photos_mounts.to||M|Where the folder appears inside the container, under its photos folder (e.g. `library`)|

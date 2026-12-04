# Books

Cataloging either EPUB or PDF books, audiobooks and making them available, searchable, exportable onto eBook readers and more is a pretty great thing to have.

## Requirements

- Free and Open source, preferably 0$ cost
- Preferably has companion apps that help me download books or suggest books that I do not have that fit a certain criteria

## Contenders

- [Calibre](https://calibre-ebook.com/) - The OG of this area. A fantastic tool for its age, has several problems when containerised, including its reliance on a KasmVNC server instance for the UI, which is near impossible to use on mobile and is relatively resource-heavy
  - [Calibre Web](https://github.com/janeczku/calibre-web) - Calibre-Web is a web app that offers a clean and intuitive interface for browsing, reading, and downloading eBooks using a valid Calibre database. Not has all the features of Calibre unfortunately.
  - [Calibre Web Automated](https://github.com/crocodilestick/Calibre-Web-Automated) - Making Calibre-Web your dream, all-in-one self-hosted digital library solution. Combining the modern lightweight web UI from Calibre-Web with the robust, versatile feature set of Calibre, with a slew of extra features and automations thrown in on top.
- [BookLore](https://github.com/booklore-app/booklore) - A modern, beautiful interface designed for book lovers
  - [Grimmory](https://grimmory.org/) - Grimmory is an independent community fork of Booklore.
- [AudioBookShelf](https://www.audiobookshelf.org/) - Specializes in Audiobooks and Podcasts
- [Kavita](https://www.kavitareader.com/) - Lightning fast and privacy-friendly, Kavita is a self‑hosted digital library for EPUB, PDF, comics and manga — with built‑in readers (single, double page, and webtoon mode), OPDS, and rich metadata. Install and share your server in minutes.
- [Biblioteca](https://github.com/biblioverse/biblioteca)
- [Komga](https://komga.org/) - A media server for your comics, mangas, BDs, magazines and eBooks
- [Stump](https://www.stumpapp.dev/) - A free and open source comics, manga and digital book server with OPDS support
- [BookOrbit](https://bookorbit.app/) - A self-hosted library management and reading platform for ebooks, PDFs, audiobooks, and comics.

### Companion apps

- [Shelfmark](https://github.com/calibrain/shelfmark) - A unified web interface for searching and aggregating books and audiobook downloads from multiple sources - all in one place. Works out of the box with popular web sources, no configuration required. Add metadata providers, additional release sources, and download clients to create a single hub for building your digital library.

## Usage

### Ansible inventory setup

Variables that are shared more widely than this group of Apps are not listed here, but in the more generic README files higher up in the folder structure. Only the variables shared by the Apps of this group are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |books_mounts|host|O|A list of the book folders to mount into the container|
    |books_mounts.from||M|The folder on the host|
    |books_mounts.to||M|The sub-folder name under `/books` inside the container|

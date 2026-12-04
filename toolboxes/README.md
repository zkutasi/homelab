# Tools

These are some useful tools combined into selfhosted images.

## Requirements

N/A

## Contenders

### PDF tools

- [StirlingPDF](https://www.stirlingpdf.com/) - No1 PDF Application on GitHub that lets you edit PDFs on any device anywhere
- [BentoPDF](https://www.bentopdf.com) - The Privacy First PDF Toolkit
- [PDFCraft](https://pdfcraft.devtoolcafe.com/) - A free, privacy-focused PDF toolkit that runs entirely in your browser. With 90+ professional tools, you can edit, convert, merge, split, and secure your PDF files without ever uploading them to a server.
- [PDFDing](https://www.pdfding.com/) - Selfhosted PDF manager, viewer and editor offering a seamless user experience on multiple devices.

### File Converters

- [ConvertX](https://github.com/C4illin/ConvertX) - Self-hosted online file converter. Supports 1000+ formats
- [Vert](https://vert.sh/) - The next-generation file converter. Open source, fully local* and free forever.
- [Transmute](https://transmute.sh/) - Self hosted file converter and compression tool for images, video, audio, json, excel and more. Supports over 3,000 conversions!
- [Converttoit](https://convert.to.it/) - Truly universal online file converter

### Media converters

- [Reubah](https://github.com/dendianugerah/reubah) - a web-based tool for processing images and converting documents with a simple interface
- [Mazanoke](https://mazanoke.com/) - A self-hosted local image optimizer that runs in your browser
- [SnapOtter](https://snapotter.com/) - Open-source, self-hosted file-processing tool. Convert, compress, OCR, transcribe & run local AI across image, video, audio, PDF & documents, via UI, REST API & pipelines. Your files never leave your network.

### Network

- [Networking Toolbox](https://github.com/lissy93/networking-toolbox) - 100+ offline-first networking tools and utilities
- [Web-Check](https://web-check.xyz/) - All-in-one OSINT tool for analysing any website

### Other

- [13ft](https://github.com/wasi-master/13ft) - This is a simple self hosted server that has a simple but powerful interface to block ads, paywalls, and other nonsense. Specially for sites like medium, new york times which have paid articles that you normally cannot read. Now I do want you to support the creators you benefit from but if you just wanna see one single article and move on with your day then this might be helpful
- [Omni Tools](https://github.com/iib0011/omni-tools) - Self-hosted collection of powerful web-based tools for everyday tasks. No ads, no tracking, just fast, accessible utilities right from your browser!
- [IT Tools](https://github.com/CorentinTh/it-tools) - Collection of handy online tools for developers, with great UX.
- [CyberChef](https://gchq.github.io/CyberChef/) - The Cyber Swiss Army Knife - a web app for encryption, encoding, compression and data analysis

## Usage

### Ansible inventory setup

Variables that are shared more widely than this group of Apps are not listed here, but in the more generic README files higher up in the folder structure. Only the variables shared by the Apps of this group are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|

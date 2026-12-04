# Asset Management

Whether it is only for IT equipment, computer or the entire item list in the Home, tracking what you have and where is a good idea. Usually also incorporates attaching PDF documents like User Manuals or receipts and also able to track Warranties.

## Requirements

- Free and Open source, preferably 0$ cost
- Ability to track the WHAT and the WHERE (sub-locations)
- Able to attach warranty information, PDF documents, receipts

## Contenders

- [Homebox](https://homebox.software/en/) - HomeBox is the inventory and organization system built for the Home User! The original is archived in 2024, but several forks live through.
- [Snipe-IT](https://snipeitapp.com/) - This is a FOSS project for asset management in IT Operations. Knowing who has which laptop, when it was purchased in order to depreciate it correctly, handling software licenses, etc.
- [DumbAssets](https://github.com/DumbWareio/DumbAssets) - A stupid simple asset tracker for keeping track of your physical assets, their components, and applicable warranties and routine maintenance.
- [NetBox](https://netboxlabs.com/) - NetBox functions as the source of truth for your network infrastructure. Its job is to define and validate the intended state of all network components and resources. NetBox does not interact with network nodes directly; rather, it makes this data available programmatically to purpose-built automation, monitoring, and assurance tools.
- [Warracker](https://warracker.com/) - An open source, self-hostable warranty tracker to monitor expirations, store receipts, files.
- [Grocy](https://grocy.info/) - Grocy is a web-based self-hosted groceries & household management solution for your home.
- [Rackula](https://count.racku.la/) - Plan your rack layout. Drag your devices in, move them around, export it. It runs in your browser. You can close the tab whenever you want.
- [VoucherVault](https://github.com/l4rm4nd/VoucherVault) - Django web application to store and manage vouchers, coupons, loyalty and gift cards digitally

## Usage

### Ansible inventory setup

Variables that are shared more widely than this group of Apps are not listed here, but in the more generic README files higher up in the folder structure. Only the variables shared by the Apps of this group are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|

# Budgeting

When it comes to money, finances, or investments, there are a few apps to help out to keep a budget, make it painfully visible and help keep track of things.

## Requirements

- Free and Open source, preferably 0$ cost
- Ability to show a flow-graph: Where the money goes visually
- Some form of ability to import spending from my Bank account or statement PDFs/Exports. I can export in CSV, XLS and JSON from my Bank.
  - For automatic imports
    - [GoCardless](https://gocardless.com/)
    - [SimpleFIN](https://www.simplefin.org/)
    - [LunchFlow](https://www.lunchflow.app/)
  - For manual imports
    - Handle re-importing (for example every X days I export the yearly statement) and omit the already imported transactions (for example using a transactionID or date+amount)
    - Handle flexibly the CSV format: encoding, delimiter, headers, date formats, and signed amounts, or even weird stuff (like NBSP separator in the amount)

## Contenders

- [Firefly III](https://firefly-iii.org/) - Extremely complex app, but has the most features, also [third party tooling](https://docs.firefly-iii.org/references/firefly-iii/third-parties/apps/) is available like Phone apps, importers and more.
- [Actual Budget](https://actualbudget.org/) - A local-first personal finance app
- [What you Get is What You Have (WYGIWYH)](https://github.com/eitchtee/WYGIWYH) - A simple but powerful self-hosted finance tracker
- [EZBookkeeping](https://ezbookkeeping.mayswind.net/) - ezBookkeeping is an open source, powerful, self-hosted personal finance app that is easy to use.
- [Ocular](https://simonwep.github.io/ocular/) - One needs to type the numbers manually as import only supports Google Sheets's Annual Planner. Separate money flow into income and expenses and create groups, where one need to manually sum those groups per month (it seems), like Groceries. Very simple, not really easy to automate.
- [OpenBudgeteer](https://github.com/TheAxelander/OpenBudgeteer) - Based on the Bucket Budgeting principle. Simply it has 4 bucket types, supports CSV imports from bank documents (format is a question). Euro only?
- [BudgetBoard](https://budgetboard.net/) - A simple app for tracking monthly spending and working towards financial goals.
- [ExpenseOwl](https://github.com/Tanq16/ExpenseOwl) - Extremely simple, self-hosted expense tracker with a beautiful UI.
- [Sure](https://github.com/we-promise/sure) - A Fork of the discontinued [Maybe](https://github.com/maybe-finance/maybe) app
- [Wally](https://github.com/polius/Wally) - Based on ExpenseOwl, a very small fork

### Portfolio trackers

- [Ghostfolio](https://ghostfol.io/)
- [Rotki](https://github.com/rotki/rotki)
- [Wealthfolio](https://github.com/afadil/wealthfolio)
- [Investbrain](https://github.com/investbrainapp/investbrain)
- [Portfolio Performance](https://www.portfolio-performance.info/en/)

### Recurring subscription tracking

- [Wallos](https://wallosapp.com/)
- [MonetR](https://monetr.app/)
- [Subtrackr](https://github.com/bscott/subtrackr)
- [Billmanager](https://github.com/brdweb/billmanager)

## Usage

### Ansible inventory setup

Variables that are shared more widely than this group of Apps are not listed here, but in the more generic README files higher up in the folder structure. Only the variables shared by the Apps of this group are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|

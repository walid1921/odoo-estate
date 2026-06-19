# TWEECORE Odoo 19 Enterprise Template
#### This is part of TWEECORE solutions for medium and large enterprises.

This template bundles Odoo 19 Enterprise with infrastructure-as-code, CI pipelines and lint tooling, ready to fork per customer.

**What's inside:**

- **Odoo 19 + Odoo 19 Enterprise** pinned via submodules (`odoo/`, `addons/community/`, `addons/enterprise/`)
- **Custom addons** in `addons/custom/`
- **Deployment**: Terraform + Docker on a remote host (Traefik, Mailpit, Portainer, optional Grafana/Loki, n8n, Zabbix), see [infra/README.md](infra/README.md)
- **CI/CD**: Bitbucket Pipelines for build, deploy, lint, submodule sync, template sync

## Odoo Setup

> Local development only, for production use the Terraform-managed Docker setup.

### Required

Pull addon submodules (shallow + parallel for speed):
```shell
git submodule update --init --recursive --depth=1 --jobs=4
```

Create a copy of the example configuration file:
```shell
cp odoo.conf.example odoo.conf
```
Edit `odoo.conf` and set your database credentials.

### Initialize the database

Create a fresh Odoo database with German locale and an admin password:

```shell
./odoo-bin db -c odoo.conf init odoo --force --language de_DE --country de --password admin
```

Replace `odoo` with the database name from your `odoo.conf` and `admin` with the password you want for the admin user.

| Flag               | Effect                                                                                     |
|--------------------|--------------------------------------------------------------------------------------------|
| `--force`          | Drops the database if it already exists                                                    |
| `--language de_DE` | Installs German translations and sets it as default UI language                            |
| `--country de`     | Sets the company country, affects accounting localizations, fiscal positions, VAT defaults |
| `--password <pwd>` | Sets the `admin` user's password                                                           |

After init you can also pre-install modules with `-i module_a,module_b` on the next start, or via the UI (Apps → Activate).

### Devenv (Nix)

Sets up a Python 3.13 virtualenv from `requirements.txt`, makes `ruff` available, and runs `./odoo-bin`. Postgres must be running separately and configured in `odoo.conf`. Requires [devenv](https://devenv.sh/) and [nix](https://nixos.org/download/) installed.
```shell
devenv up
```

To update a module without restarting the running server:
```shell
update <module_name>
```

Runs ./odoo-bin -u <module_name> --stop-after-init. 

> Note: Python code changes still require a devenv up restart since the running process has the old classes cached.

### Manual

Install the required Python packages:
```shell
pip install -r requirements.txt
```

Initialize the database with:
```shell
./odoo-bin -c odoo.conf -i base
```

Run Odoo with:
```shell
./odoo-bin -c odoo.conf
```

## Deployment Setup

Production runs via Docker on a Terraform-managed host. See the [Terraform IaC guide](infra/README.md) for automated provisioning of Odoo environments and helper services.

## Make Targets

| Target                                   | Description                                                                                      |
|------------------------------------------|--------------------------------------------------------------------------------------------------|
| `make lint-fix`                          | Run `ruff check` on `addons/custom`, write JUnit report to `test-reports/ruff.xml`               |
| `make submodule-update SUBMODULE=<path>` | Shallow-update a single submodule to its tracking branch (e.g. `SUBMODULE=odoo`)                 |
| [DEPRECATED] `make template-sync`        | Create a `sync/template-YYYY-MM-DD` branch with the latest template merged in. Run inside a fork |
| `make i18n-export ADDON=<name>`          | Export translations for an addon via `odoo-bin i18n export`                                      |
| `make i18n-compile ADDON=<name>`         | Compile `.po` → `.mo` for an addon (needs `msgfmt` / gettext)                                    |

## Bitbucket Custom Pipelines

Trigger manually via **Pipelines → Run pipeline → Custom**:

| Pipeline                                                       | Purpose                                                                                                                                   |
|----------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------|
| `deployment-production` / `deployment-test` / `deployment-dev` | Build, push, and deploy the Odoo image to the respective environment                                                                      |
| `tf-global`                                                    | Plan and apply the global Terraform workspace (Traefik, Mailpit, n8n, Grafana, …)                                                         |
| `submodule-update`                                             | Update a single submodule (`odoo`, `addons/community`, or `addons/enterprise`) and push the commit                                        |
| `submodule-update-all`                                         | Update all three submodules in one pipeline run                                                                                           |
| [DEPRECATED] `sync-template`                                   | Pull the latest template changes into a `sync/template-YYYY-MM-DD` branch and push it. The step prints both PR and CLI merge instructions |

---

# Odoo

[![Build Status](https://runbot.odoo.com/runbot/badge/flat/1/master.svg)](https://runbot.odoo.com/runbot)
[![Tech Doc](https://img.shields.io/badge/master-docs-875A7B.svg?style=flat&colorA=8F8F8F)](https://www.odoo.com/documentation/master)
[![Help](https://img.shields.io/badge/master-help-875A7B.svg?style=flat&colorA=8F8F8F)](https://www.odoo.com/forum/help-1)
[![Nightly Builds](https://img.shields.io/badge/master-nightly-875A7B.svg?style=flat&colorA=8F8F8F)](https://nightly.odoo.com/)

Odoo is a suite of web based open source business apps.

The main Odoo Apps include an [Open Source CRM](https://www.odoo.com/page/crm),
[Website Builder](https://www.odoo.com/app/website),
[eCommerce](https://www.odoo.com/app/ecommerce),
[Warehouse Management](https://www.odoo.com/app/inventory),
[Project Management](https://www.odoo.com/app/project),
[Billing &amp; Accounting](https://www.odoo.com/app/accounting),
[Point of Sale](https://www.odoo.com/app/point-of-sale-shop),
[Human Resources](https://www.odoo.com/app/employees),
[Marketing](https://www.odoo.com/app/social-marketing),
[Manufacturing](https://www.odoo.com/app/manufacturing),
[...](https://www.odoo.com/)

Odoo Apps can be used as stand-alone applications, but they also integrate seamlessly so you get
a full-featured [Open Source ERP](https://www.odoo.com) when you install several Apps.

## Getting started with Odoo

For a standard installation please follow the [Setup instructions](https://www.odoo.com/documentation/master/administration/install/install.html)
from the documentation.

To learn the software, we recommend the [Odoo eLearning](https://www.odoo.com/slides),
or [Scale-up, the business game](https://www.odoo.com/page/scale-up-business-game).
Developers can start with [the developer tutorials](https://www.odoo.com/documentation/master/developer/howtos.html).

## Security

If you believe you have found a security issue, check our [Responsible Disclosure page](https://www.odoo.com/security-report)
for details and get in touch with us via email.

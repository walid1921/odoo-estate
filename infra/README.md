# Terraform IaC

This directory contains Terraform code for provisioning the required infrastructure for a productive Odoo environment on
a Docker host.

## Usage

### Quickstart - Required Variables

Minimal set of variables you must provide in Bitbucket repository pipelines variables:

```env
# Terraform backend (S3)
AWS_ACCESS_KEY_ID=
AWS_SECRET_ACCESS_KEY=
TF_S3_BUCKET=

# Project identity
TF_VAR_PROJECT_NAME=
TF_VAR_OP_SERVICE_ACCOUNT_TOKEN=

# Docker host & registry
TF_VAR_DOCKER_HOST_IP=
TF_VAR_DOCKER_REGISTRY_USER=
TF_VAR_DOCKER_REGISTRY_PASSWORD=

# Cloudflare (token also needed for ACME DNS challenge)
TF_VAR_CF_DNS_API_TOKEN=

# Entra ID / OIDC SSO
TF_VAR_ENTRA_PROVIDERS_OIDC_CLIENT_ID=
TF_VAR_ENTRA_PROVIDERS_OIDC_CLIENT_SECRET=
```

Everything else has a sensible default, see the reference tables below for overrides.

### Available Environment Variables

#### Terraform Backend (S3)

| Variable                                       | Required | Default                                          | Description                                      |
|------------------------------------------------|----------|--------------------------------------------------|--------------------------------------------------|
| `AWS_ACCESS_KEY_ID`                            | Yes      |                                                  | AWS access key ID for S3 authentication          |
| `AWS_SECRET_ACCESS_KEY`                        | Yes      |                                                  | AWS secret access key for S3 authentication      |
| `TF_S3_BUCKET`                                 | Yes      |                                                  | S3 bucket name for storing Terraform state       |

#### Project

| Variable                                       | Required | Default                                          | Description                                      |
|------------------------------------------------|----------|--------------------------------------------------|--------------------------------------------------|
| `TF_VAR_OP_SERVICE_ACCOUNT_TOKEN`              | Yes      |                                                  | 1Password service account token for Terraform    |
| `TF_VAR_PROJECT_NAME`                          | Yes      |                                                  | Project name used to derive domains, vault names |
| `TF_VAR_BASE_DOMAIN`                           | No       | `tweecore.cloud`                                 | Base domain suffix (must be the Cloudflare zone when `ENABLE_CLOUDFLARE_DNS=true`) |

#### Docker

| Variable                                       | Required | Default                                          | Description                                      |
|------------------------------------------------|----------|--------------------------------------------------|--------------------------------------------------|
| `TF_VAR_DOCKER_HOST_IP`                        | Yes      |                                                  | Public IPv4 address of the Docker host. Used to derive `DOCKER_HOST` and as target for Cloudflare A records |
| `TF_VAR_DOCKER_HOST_USER`                      | No       | `docker`                                         | SSH user for connecting to the remote Docker daemon. Used when `DOCKER_HOST` is auto-derived |
| `TF_VAR_DOCKER_HOST`                           | No       | `ssh://${DOCKER_HOST_USER}@${DOCKER_HOST_IP}`    | Explicit Docker daemon URI. Set only for non-SSH connections (e.g. `unix:///var/run/docker.sock`) |
| `TF_VAR_DOCKER_REGISTRY`                       | No       | `registry.heptacom.de`                           | Docker registry to pull images from              |
| `TF_VAR_DOCKER_REGISTRY_USER`                  | Yes      |                                                  | Docker registry username                         |
| `TF_VAR_DOCKER_REGISTRY_PASSWORD`              | Yes      |                                                  | Docker registry password (mark as secured)       |
| `TF_VAR_ODOO_SUB_DOMAIN`                       | No       | `odoo`                                           | Subdomain for Odoo                               |
| `TF_VAR_NETWORK_TRAEFIK`                       | No       | `traefik`                                        | Docker network for Traefik                       |
| `TF_VAR_NETWORK_DATABASE`                      | No       | `database`                                       | Docker network for databases                     |

`TF_VAR_DOCKER_ODOO_IMAGE` is computed by the pipeline at runtime as `${TF_VAR_DOCKER_REGISTRY}/${REGISTRY_IMAGE_SLUG}:${BITBUCKET_BRANCH}`, you do not need to set it manually.

#### Pipeline-only Variables (Bitbucket Cloud)

These are read by `bitbucket-pipelines.yml` and not by Terraform directly:

| Variable                                       | Required | Default                                                           | Description                                      |
|------------------------------------------------|----------|-------------------------------------------------------------------|--------------------------------------------------|
| `DOCKER_REGISTRY_PROJECT_TWEECORE_ODOO`        | No       | `tweecore`                                                         | Registry path prefix (e.g. `tweecore-odoo`). Combined with `BITBUCKET_REPO_SLUG` to derive `REGISTRY_IMAGE_SLUG` |
| `REGISTRY_IMAGE_SLUG`                          | No       | `${DOCKER_REGISTRY_PROJECT_TWEECORE_ODOO}/${BITBUCKET_REPO_SLUG}` | Image path within the registry. Override only for unusual paths |
| `BITBUCKET_PACKAGES_TOKEN` / `_USERNAME`       | Auto     |                                                                   | Provided automatically by Bitbucket. Used for the build cache in `crg.apkg.io` |

#### Cloudflare

| Variable                                       | Required | Default                                          | Description                                      |
|------------------------------------------------|----------|--------------------------------------------------|--------------------------------------------------|
| `TF_VAR_CF_DNS_API_TOKEN`                      | Yes      |                                                  | Cloudflare API Token. Needs `Zone:DNS:Edit` for ACME DNS challenge; additionally `Zone:Zone:Read` when `ENABLE_CLOUDFLARE_DNS=true` |
| `TF_VAR_ENABLE_CLOUDFLARE_DNS`                 | No       | `true`                                           | Manage DNS records via the Cloudflare provider. Set to `false` for forks that use a different DNS provider or maintain records manually |

When `ENABLE_CLOUDFLARE_DNS=true` (default), the following DNS records are created:

- One `A` record at `${PROJECT_NAME}.${BASE_DOMAIN}` pointing to `DOCKER_HOST_IP`
- `CNAME` records for each service (`odoo`, `traefik`, `fwa`, `portainer`, `mail`, plus `n8n` / `grafana` when enabled), pointing back to the apex

The parent zone is looked up by `BASE_DOMAIN` (default `tweecore.cloud`); records are created as subdomains of `${PROJECT_NAME}.${BASE_DOMAIN}`.

If you previously created these records manually, delete them in the Cloudflare dashboard before the first apply, or `terraform import` them.

When `ENABLE_CLOUDFLARE_DNS=false`, no Cloudflare records are managed by Terraform. The `CF_DNS_API_TOKEN` is still required for the ACME DNS challenge in Traefik (Let's Encrypt cert issuance), but only needs `Zone:DNS:Edit` permission.

#### Entra OIDC

| Variable                                       | Required | Default                                          | Description        |
|------------------------------------------------|----------|--------------------------------------------------|--------------------|
| `TF_VAR_ENTRA_PROVIDERS_OIDC_ISSUER_URL`       | No       | `https://login.microsoftonline.com/common/v2.0`  | OIDC Issuer URL    |
| `TF_VAR_ENTRA_PROVIDERS_OIDC_CLIENT_ID`        | Yes      |                                                  | OIDC Client ID     |
| `TF_VAR_ENTRA_PROVIDERS_OIDC_CLIENT_SECRET`    | Yes      |                                                  | OIDC Client Secret |

#### N8N

| Variable                                       | Required | Default                                          | Description                                      |
|------------------------------------------------|----------|--------------------------------------------------|--------------------------------------------------|
| `TF_VAR_ENABLE_N8N`                            | No       | `false`                                          | Enable n8n                                       |

#### Zabbix Agent

| Variable                                       | Required | Default                                          | Description                                      |
|------------------------------------------------|----------|--------------------------------------------------|--------------------------------------------------|
| `TF_VAR_ENABLE_ZABBIX_AGENT`                   | No       | `false`                                          | Enable Zabbix Agent 2                            |
| `TF_VAR_ZABBIX_SERVER_HOST`                    | No       | `zabbix.heptacom.de`                             | Hostname or IP of the Zabbix Server              |
| `TF_VAR_ZABBIX_VERSION`                        | No       | `latest`                                         | Zabbix Agent version                             |
| `TF_VAR_ZABBIX_AGENT_ACTIVE`                   | No       | `true`                                           | Operate in active mode                           |

#### Zabbix Proxy

| Variable                                       | Required | Default                                          | Description                                      |
|------------------------------------------------|----------|--------------------------------------------------|--------------------------------------------------|
| `TF_VAR_ENABLE_ZABBIX_PROXY`                   | No       | `false`                                          | Enable Zabbix Proxy                              |

#### Grafana

| Variable                                       | Required | Default                                          | Description                                      |
|------------------------------------------------|----------|--------------------------------------------------|--------------------------------------------------|
| `TF_VAR_ENABLE_GRAFANA`                        | No       | `false`                                          | Enable Grafana, Loki and the Loki log driver     |

When `ENABLE_GRAFANA=true`, the following happens automatically:

- **Grafana** is deployed at `grafana.<BASE_DOMAIN>` with SSO via Entra ID
- **Loki** is deployed as an internal log aggregator (port `3100` bound to `127.0.0.1`)
- **Loki Docker log driver plugin** is installed on the Docker host
- **All containers** send their logs to Loki via the log driver
- **Loki is pre-configured as the default datasource** in Grafana
- Admin credentials are auto-generated and stored in 1Password as `Grafana Admin`

#### Traefik Dynamic Proxies

| Variable                                       | Required | Default                                          | Description                                      |
|------------------------------------------------|----------|--------------------------------------------------|--------------------------------------------------|
| `TF_VAR_TRAEFIK_PROXIES`                       | No       | `{}`                                             | Dynamic reverse proxy entries (see below)        |

Pass a map of proxy entries to route external domains to internal services:

```dotenv
TF_VAR_TRAEFIK_PROXIES='{
  "nas" = {
    host     = "nas.example.com"
    target   = "10.100.1.120"
    port     = 443
    insecure = true
  }
}'
```

Each entry gets its own TLS certificate via Let's Encrypt and SSO via Entra ID.
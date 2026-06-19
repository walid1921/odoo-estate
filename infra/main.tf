module "global" {
  source = "./modules/global"

  BASE_DOMAIN                        = local.BASE_DOMAIN
  NETWORK_TRAEFIK                    = var.NETWORK_TRAEFIK
  NETWORK_DATABASE                   = var.NETWORK_DATABASE
  ENABLE_N8N                         = var.ENABLE_N8N
  ENABLE_GRAFANA                     = var.ENABLE_GRAFANA
  ENABLE_ZABBIX_AGENT                = var.ENABLE_ZABBIX_AGENT
  ENABLE_ZABBIX_PROXY                = var.ENABLE_ZABBIX_PROXY
  ZABBIX_SERVER_HOST                 = var.ZABBIX_SERVER_HOST
  ZABBIX_VERSION                     = var.ZABBIX_VERSION
  ZABBIX_AGENT_ACTIVE                = var.ZABBIX_AGENT_ACTIVE
  CF_DNS_API_TOKEN                   = var.CF_DNS_API_TOKEN
  CF_ZONE_ID                         = local.CF_ZONE_ID
  ENABLE_CLOUDFLARE_DNS              = var.ENABLE_CLOUDFLARE_DNS
  DOCKER_HOST_IP                     = var.DOCKER_HOST_IP
  OP_VAULT_NAME                      = local.OP_VAULT_NAME
  PROJECT_NAME                       = var.PROJECT_NAME
  ENTRA_PROVIDERS_OIDC_CLIENT_ID     = var.ENTRA_PROVIDERS_OIDC_CLIENT_ID
  ENTRA_PROVIDERS_OIDC_CLIENT_SECRET = var.ENTRA_PROVIDERS_OIDC_CLIENT_SECRET
  ENTRA_PROVIDERS_OIDC_ISSUER_URL    = var.ENTRA_PROVIDERS_OIDC_ISSUER_URL
  TRAEFIK_PROXIES                    = var.TRAEFIK_PROXIES
}

module "docker" {
  source = "./modules/docker"

  OP_VAULT_NAME         = local.OP_VAULT_NAME
  BASE_DOMAIN           = local.BASE_DOMAIN
  ODOO_SUB_DOMAIN       = var.ODOO_SUB_DOMAIN
  NETWORK_TRAEFIK       = var.NETWORK_TRAEFIK
  NETWORK_DATABASE      = var.NETWORK_DATABASE
  ENV_PREFIX            = terraform.workspace
  DOCKER_ODOO_IMAGE     = var.DOCKER_ODOO_IMAGE
  ENABLE_GRAFANA        = var.ENABLE_GRAFANA
  CF_ZONE_ID            = local.CF_ZONE_ID
  ENABLE_CLOUDFLARE_DNS = var.ENABLE_CLOUDFLARE_DNS
}

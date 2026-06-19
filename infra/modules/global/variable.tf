################################################################
# CORE CONFIGURATION
################################################################

variable "PROJECT_NAME" {
  description = "The project name used to derive domains, vault names, etc."
  type        = string
}

variable "OP_VAULT_NAME" {
  description = "The name of the 1Password vault containing deployment secrets"
  type        = string
}

variable "BASE_DOMAIN" {
  description = "The base domain used to derive service subdomains"
  type        = string
}

variable "NETWORK_TRAEFIK" {
  description = "The Docker network for Traefik"
  type        = string
}

variable "NETWORK_DATABASE" {
  description = "The Docker network for the databases"
  type        = string
}

variable "CF_DNS_API_TOKEN" {
  description = "Cloudflare DNS API Token for ACME DNS Challenge"
  type        = string
  sensitive   = true
}

variable "CF_ZONE_ID" {
  description = "Cloudflare Zone ID for the parent domain"
  type        = string
}

variable "ENABLE_CLOUDFLARE_DNS" {
  description = "Whether to manage DNS records via the Cloudflare provider"
  type        = bool
  default     = true
}

variable "DOCKER_HOST_IP" {
  description = "Public IPv4 address of the Docker host (target for A records)"
  type        = string
}

################################################################
# ENTRA OIDC CONFIGURATION
################################################################

variable "ENTRA_PROVIDERS_OIDC_ISSUER_URL" {
  description = "The OIDC Issuer URL for Entra ID"
  type        = string
}

variable "ENTRA_PROVIDERS_OIDC_CLIENT_ID" {
  description = "The OIDC Client ID for Entra ID"
  type        = string
}

variable "ENTRA_PROVIDERS_OIDC_CLIENT_SECRET" {
  description = "The OIDC Client Secret for Entra ID"
  type        = string
  sensitive   = true
}

################################################################
# N8N CONFIGURATION
################################################################

variable "ENABLE_N8N" {
  description = "Whether to enable n8n"
  type        = bool
  default     = false
}

variable "N8N_POSTGRES_PORT" {
  description = "PostgreSQL port"
  type        = number
  default     = 5432
}

variable "N8N_POSTGRES_USER" {
  description = "PostgreSQL user"
  type        = string
  default     = "n8n"
}

variable "N8N_POSTGRES_DB" {
  description = "PostgreSQL database name"
  type        = string
  default     = "n8n"
}

################################################################
# ZABBIX AGENT CONFIGURATION
################################################################

variable "ENABLE_ZABBIX_AGENT" {
  description = "Whether to enable Zabbix Agent"
  type        = bool
  default     = false
}

variable "ZABBIX_SERVER_HOST" {
  description = "The hostname or IP address of the Zabbix Server"
  type        = string
  default     = "zabbix.heptacom.de"
}

variable "ZABBIX_VERSION" {
  description = "The version of Zabbix Agent to use"
  type        = string
  default     = "latest"
}

variable "ZABBIX_AGENT_ACTIVE" {
  description = "Whether the Zabbix Agent should operate in active mode"
  type        = bool
  default     = true
}

################################################################
# ZABBIX PROXY CONFIGURATION
################################################################

variable "ENABLE_ZABBIX_PROXY" {
  description = "Whether to enable Zabbix Proxy"
  type        = bool
  default     = false
}

variable "ZABBIX_PROXY_DB_USER" {
  description = "MySQL user for Zabbix Proxy database"
  type        = string
  default     = "zabbix"
}

variable "ZABBIX_PROXY_DB_NAME" {
  description = "MySQL database name for Zabbix Proxy"
  type        = string
  default     = "zabbix_proxy"
}

################################################################
# GRAFANA CONFIGURATION
################################################################

variable "ENABLE_GRAFANA" {
  description = "Whether to enable Grafana"
  type        = bool
  default     = false
}

variable "GRAFANA_POSTGRES_PORT" {
  description = "PostgreSQL port for Grafana"
  type        = number
  default     = 5432
}

variable "GRAFANA_POSTGRES_USER" {
  description = "PostgreSQL user for Grafana"
  type        = string
  default     = "grafana"
}

variable "GRAFANA_POSTGRES_DB" {
  description = "PostgreSQL database name for Grafana"
  type        = string
  default     = "grafana"
}


################################################################
# TRAEFIK PROXY CONFIGURATION
################################################################

variable "TRAEFIK_PROXIES" {
  description = "Dynamic Traefik reverse proxy entries"
  type = map(object({
    host     = string
    target   = string
    port     = optional(number, 80)
    insecure = optional(bool, false)
  }))
  default = {}
}

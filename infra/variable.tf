################################################################
# PROJECT CONFIGURATION
################################################################

variable "OP_SERVICE_ACCOUNT_TOKEN" {
  description = "The 1Password service account token for Terraform"
  type        = string
}

variable "PROJECT_NAME" {
  description = "The project name used to derive domains, vault names, etc."
  type        = string
}

variable "BASE_DOMAIN" {
  default = "tweecore.cloud"
}

################################################################
# DOCKER CONFIGURATION
################################################################

variable "DOCKER_HOST" {
  description = "Optional explicit Docker daemon URI. If empty, derived from DOCKER_HOST_IP and DOCKER_HOST_USER as ssh://USER@IP. Set this directly only for non-SSH connections (e.g. unix:///var/run/docker.sock for local development)."
  type        = string
  default     = ""
}

variable "DOCKER_HOST_USER" {
  description = "SSH user for connecting to the remote Docker daemon. Used only when DOCKER_HOST is derived from DOCKER_HOST_IP."
  type        = string
  default     = "docker"
}

variable "DOCKER_REGISTRY" {
  description = "The Docker registry to pull images from"
  type        = string
  default     = "registry.heptacom.de"
}

variable "DOCKER_REGISTRY_USER" {
  default = ""
}

variable "DOCKER_REGISTRY_PASSWORD" {
  sensitive = true
  default   = ""
}

variable "DOCKER_ODOO_IMAGE" {
  default = ""
}

variable "ODOO_SUB_DOMAIN" {
  default = "odoo"
}

variable "NETWORK_TRAEFIK" {
  default = "traefik"
}

variable "NETWORK_DATABASE" {
  default = "database"
}

################################################################
# CLOUDFLARE CONFIGURATION
################################################################

variable "CF_DNS_API_TOKEN" {
  sensitive = true
}

variable "ENABLE_CLOUDFLARE_DNS" {
  description = "Whether to manage DNS records via the Cloudflare provider."
  type        = bool
  default     = true
}

variable "DOCKER_HOST_IP" {
  description = "Public IPv4 address of the Docker host (target for Cloudflare A records)"
  type        = string
}

################################################################
# ENTRA OIDC CONFIGURATION
################################################################

variable "ENTRA_PROVIDERS_OIDC_ISSUER_URL" {
  default = "https://login.microsoftonline.com/common/v2.0"
}

variable "ENTRA_PROVIDERS_OIDC_CLIENT_ID" {}

variable "ENTRA_PROVIDERS_OIDC_CLIENT_SECRET" {
  sensitive = true
}

################################################################
# N8N CONFIGURATION
################################################################

variable "ENABLE_N8N" {
  default = false
}

################################################################
# ZABBIX AGENT CONFIGURATION
################################################################

variable "ENABLE_ZABBIX_AGENT" {
  default = false
}

variable "ZABBIX_SERVER_HOST" {
  default = "zabbix.heptacom.de"
}

variable "ZABBIX_VERSION" {
  default = "latest"
}

variable "ZABBIX_AGENT_ACTIVE" {
  default = true
}

################################################################
# ZABBIX PROXY CONFIGURATION
################################################################

variable "ENABLE_ZABBIX_PROXY" {
  default = false
}

################################################################
# GRAFANA CONFIGURATION
################################################################

variable "ENABLE_GRAFANA" {
  default = false
}


################################################################
# TRAEFIK PROXY CONFIGURATION
################################################################

variable "TRAEFIK_PROXIES" {
  description = "Dynamic Traefik reverse proxy entries. Example: {\"nas\":{\"target\":\"10.100.1.120\",\"host\":\"nas.tweecore.cloud\",\"port\":443,\"insecure\":true}}"
  type = map(object({
    host     = string
    target   = string
    port     = optional(number, 80)
    insecure = optional(bool, false)
  }))
  default = {}
}

################################################################
# CORE CONFIGURATION
################################################################

variable "OP_VAULT_NAME" {
  description = "The name of the 1Password vault containing deployment secrets"
  type        = string
}

variable "BASE_DOMAIN" {
  description = "The base domain used to derive service subdomains"
  type        = string
}

variable "ODOO_SUB_DOMAIN" {
  description = "The subdomain for Odoo"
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

variable "ENV_PREFIX" {
  description = "The deployment environment prefix like 'production' or 'staging'"
  type        = string
}

variable "DOCKER_ODOO_IMAGE" {
  description = "The Docker image for Odoo"
  type        = string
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

################################################################
# GRAFANA CONFIGURATION
################################################################

variable "ENABLE_GRAFANA" {
  description = "Whether to enable Grafana"
  type        = bool
  default     = false
}

################################################################
# POSTGRES CONFIGURATION
################################################################

variable "POSTGRES_PORT" {
  description = "PostgreSQL port"
  type        = number
  default     = 5432
}

variable "POSTGRES_USER" {
  description = "PostgreSQL user"
  type        = string
  default     = "odoo"
}

variable "POSTGRES_DB" {
  description = "PostgreSQL database name"
  type        = string
  default     = "odoo"
}

data "docker_registry_image" "traefik" {
  name = "traefik:3.7.0"
}

resource "docker_image" "traefik" {
  name          = "traefik:3.7.1"
  keep_locally  = false
  force_remove  = true
  pull_triggers = [data.docker_registry_image.traefik.sha256_digest]
}

data "docker_registry_image" "portainer" {
  name = "portainer/portainer-ce:lts"
}

resource "docker_image" "portainer" {
  name          = "portainer/portainer-ce:lts"
  keep_locally  = false
  force_remove  = true
  pull_triggers = [data.docker_registry_image.portainer.sha256_digest]
}

resource "docker_image" "traefik_forward_auth" {
  name = "thomseddon/traefik-forward-auth:2"
}

resource "docker_image" "mailpit" {
  name = "axllent/mailpit"
}

data "docker_registry_image" "n8n" {
  count = var.ENABLE_N8N ? 1 : 0
  name  = "docker.n8n.io/n8nio/n8n"
}

resource "docker_image" "n8n" {
  count         = var.ENABLE_N8N ? 1 : 0
  name          = "docker.n8n.io/n8nio/n8n"
  keep_locally  = false
  force_remove  = true
  pull_triggers = [data.docker_registry_image.n8n[0].sha256_digest]
}

resource "docker_image" "postgres" {
  count = var.ENABLE_N8N ? 1 : 0
  name  = "pgvector/pgvector:pg18"
}

resource "docker_image" "zabbix_agent" {
  count = var.ENABLE_ZABBIX_AGENT ? 1 : 0
  name  = "zabbix/zabbix-agent2:${var.ZABBIX_VERSION}"
}

resource "docker_image" "zabbix_proxy" {
  count = var.ENABLE_ZABBIX_PROXY ? 1 : 0
  name  = "zabbix/zabbix-proxy-mysql:${var.ZABBIX_VERSION}"
}

resource "docker_image" "mysql" {
  count = var.ENABLE_ZABBIX_PROXY ? 1 : 0
  name  = "mysql:8.0"
}

data "docker_registry_image" "grafana" {
  count = var.ENABLE_GRAFANA ? 1 : 0
  name  = "grafana/grafana:latest"
}

resource "docker_image" "grafana" {
  count         = var.ENABLE_GRAFANA ? 1 : 0
  name          = "grafana/grafana:latest"
  keep_locally  = false
  force_remove  = true
  pull_triggers = [data.docker_registry_image.grafana[0].sha256_digest]
}

resource "docker_image" "grafana_postgres" {
  count = var.ENABLE_GRAFANA ? 1 : 0
  name  = "pgvector/pgvector:pg18"
}

resource "docker_image" "grafana_loki" {
  count = var.ENABLE_GRAFANA ? 1 : 0
  name  = "grafana/loki:3.7.0"
}

data "docker_registry_image" "prometheus" {
  count = var.ENABLE_GRAFANA ? 1 : 0
  name  = "prom/prometheus:latest"
}

resource "docker_image" "prometheus" {
  count         = var.ENABLE_GRAFANA ? 1 : 0
  name          = "prom/prometheus:latest"
  keep_locally  = false
  force_remove  = true
  pull_triggers = [data.docker_registry_image.prometheus[0].sha256_digest]
}

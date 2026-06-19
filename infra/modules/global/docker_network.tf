resource "docker_network" "traefik" {
  name = var.NETWORK_TRAEFIK
}

resource "docker_network" "database" {
  name = var.NETWORK_DATABASE
}

resource "docker_network" "n8n" {
  count = var.ENABLE_N8N ? 1 : 0
  name  = "n8n"
}

resource "docker_network" "zabbix" {
  count = var.ENABLE_ZABBIX_PROXY ? 1 : 0
  name  = "zabbix"
}

resource "docker_network" "grafana" {
  count = var.ENABLE_GRAFANA ? 1 : 0
  name  = "grafana"
}

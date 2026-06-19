resource "docker_volume" "portainer_data" {
  name = "portainer_data"
}

resource "docker_volume" "mailpit_data" {
  name = "mailpit_data"
}

resource "docker_volume" "n8n_data" {
  count = var.ENABLE_N8N ? 1 : 0
  name  = "n8n_data"
}

resource "docker_volume" "zabbix_proxy_db" {
  count = var.ENABLE_ZABBIX_PROXY ? 1 : 0
  name  = "zabbix_proxy_db"
}

resource "docker_volume" "grafana_postgres" {
  count = var.ENABLE_GRAFANA ? 1 : 0
  name  = "grafana_postgres_data"
}

resource "docker_volume" "grafana_data" {
  count = var.ENABLE_GRAFANA ? 1 : 0
  name  = "grafana_data"
}

resource "docker_volume" "prometheus_data" {
  count = var.ENABLE_GRAFANA ? 1 : 0
  name  = "prometheus_data"
}

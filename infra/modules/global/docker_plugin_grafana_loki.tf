resource "docker_plugin" "grafana_loki" {
  count                 = var.ENABLE_GRAFANA ? 1 : 0
  alias                 = "loki"
  name                  = "grafana/loki-docker-driver:latest"
  grant_all_permissions = true
}
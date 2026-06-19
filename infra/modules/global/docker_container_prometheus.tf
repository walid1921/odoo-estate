resource "docker_container" "prometheus" {
  count      = var.ENABLE_GRAFANA ? 1 : 0
  image      = docker_image.prometheus[0].image_id
  name       = "prometheus"
  restart    = "unless-stopped"
  log_driver = local.loki_log_driver
  log_opts   = local.loki_log_opts
  command = [
    "--config.file=/etc/prometheus/prometheus.yml",
    "--storage.tsdb.path=/prometheus",
    "--storage.tsdb.retention.time=30d",
  ]
  upload {
    file = "/etc/prometheus/prometheus.yml"
    content = yamlencode({
      global = {
        scrape_interval     = "15s"
        evaluation_interval = "15s"
      }
      scrape_configs = [
        {
          job_name     = "traefik"
          metrics_path = "/metrics"
          static_configs = [
            { targets = ["traefik:8082"] }
          ]
        }
      ]
    })
  }
  volumes {
    volume_name    = docker_volume.prometheus_data[0].name
    container_path = "/prometheus"
  }
  networks_advanced {
    name = docker_network.grafana[0].name
  }
  networks_advanced {
    name = docker_network.traefik.name
  }
}

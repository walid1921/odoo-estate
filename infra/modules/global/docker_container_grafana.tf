resource "random_password" "grafana_postgres_root_password" {
  count   = var.ENABLE_GRAFANA ? 1 : 0
  length  = 32
  special = false
}

resource "random_password" "grafana_admin_password" {
  count   = var.ENABLE_GRAFANA ? 1 : 0
  length  = 32
  special = false
}

resource "onepassword_item" "grafana_credentials" {
  count = var.ENABLE_GRAFANA ? 1 : 0
  vault = data.onepassword_vault.deployment.uuid

  title    = "Grafana Admin"
  tags     = ["grafana"]
  category = "login"

  username = "admin"
  password = random_password.grafana_admin_password[0].result
  url      = "https://${local.DOMAIN_GRAFANA}"
}

resource "onepassword_item" "grafana_postgres_credentials" {
  count = var.ENABLE_GRAFANA ? 1 : 0
  vault = data.onepassword_vault.deployment.uuid

  title    = "PostgreSQL Grafana"
  tags     = ["postgres", "grafana"]
  category = "database"

  type     = "postgresql"
  hostname = local.GRAFANA_POSTGRES_HOST
  port     = var.GRAFANA_POSTGRES_PORT
  username = var.GRAFANA_POSTGRES_USER
  password = random_password.grafana_postgres_root_password[0].result
  database = var.GRAFANA_POSTGRES_DB
}

resource "docker_container" "grafana_postgres" {
  count      = var.ENABLE_GRAFANA ? 1 : 0
  name       = local.GRAFANA_POSTGRES_HOST
  image      = docker_image.grafana_postgres[0].name
  restart    = "unless-stopped"
  log_driver = local.loki_log_driver
  log_opts   = local.loki_log_opts
  env = [
    "POSTGRES_DB=${var.GRAFANA_POSTGRES_DB}",
    "POSTGRES_USER=${var.GRAFANA_POSTGRES_USER}",
    "POSTGRES_PASSWORD=${onepassword_item.grafana_postgres_credentials[0].password}",
  ]
  volumes {
    container_path = "/var/lib/postgresql"
    volume_name    = docker_volume.grafana_postgres[0].name
  }
  networks_advanced {
    name = docker_network.grafana[0].name
  }
}

resource "docker_container" "grafana" {
  count      = var.ENABLE_GRAFANA ? 1 : 0
  name       = "grafana"
  image      = docker_image.grafana[0].image_id
  restart    = "unless-stopped"
  log_driver = local.loki_log_driver
  log_opts   = local.loki_log_opts
  networks_advanced {
    name = docker_network.grafana[0].name
  }
  networks_advanced {
    name = docker_network.traefik.name
  }
  upload {
    file = "/etc/grafana/provisioning/datasources/datasources.yaml"
    content = yamlencode({
      apiVersion = 1
      deleteDatasources = [
        { name = "Loki", orgId = 1 },
        { name = "Prometheus", orgId = 1 }
      ]
      datasources = [
        {
          name      = "Loki"
          type      = "loki"
          uid       = "loki"
          access    = "proxy"
          url       = "http://grafana-loki:3100"
          isDefault = true
          orgId     = 1
        },
        {
          name   = "Prometheus"
          type   = "prometheus"
          uid    = "prometheus"
          access = "proxy"
          url    = "http://prometheus:9090"
          orgId  = 1
        }
      ]
    })
  }
  upload {
    file = "/etc/grafana/provisioning/alerting/rules.yaml"
    content = yamlencode({
      apiVersion = 1
      groups = [{
        orgId    = 1
        name     = "Traefik"
        folder   = "Alerts"
        interval = "1m"
        rules = [{
          uid       = "traefik-5xx"
          title     = "HTTP 5xx Errors"
          condition = "C"
          for       = "5m"
          labels = {
            severity = "critical"
          }
          annotations = {
            summary     = "HTTP 5xx errors on {{ $labels.service }}"
            description = "Service {{ $labels.service }} returned 5xx errors in the last 5 minutes."
          }
          data = [
            {
              refId = "A"
              relativeTimeRange = {
                from = 300
                to   = 0
              }
              datasourceUid = "prometheus"
              model = {
                expr  = "rate(traefik_service_requests_total{code=~\"5..\"}[5m])"
                refId = "A"
              }
            },
            {
              refId = "C"
              relativeTimeRange = {
                from = 300
                to   = 0
              }
              datasourceUid = "__expr__"
              model = {
                type       = "threshold"
                expression = "A"
                refId      = "C"
                conditions = [{
                  evaluator = {
                    type   = "gt"
                    params = [0]
                  }
                }]
              }
            }
          ]
        }]
      }]
    })
  }
  env = [
    "GF_SERVER_ROOT_URL=https://${local.DOMAIN_GRAFANA}",
    "GF_DATABASE_URL=postgres://${var.GRAFANA_POSTGRES_USER}:${onepassword_item.grafana_postgres_credentials[0].password}@${local.GRAFANA_POSTGRES_HOST}:${var.GRAFANA_POSTGRES_PORT}/${var.GRAFANA_POSTGRES_DB}",
    "GF_DEFAULT_INSTANCE_NAME=${var.PROJECT_NAME}",
    "GF_SECURITY_ADMIN_USER=admin",
    "GF_SECURITY_ADMIN_PASSWORD=${random_password.grafana_admin_password[0].result}",
    "GF_PLUGINS_PREINSTALL=grafana-postgresql-datasource",
  ]
  labels {
    label = "traefik.enable"
    value = "true"
  }
  labels {
    label = "traefik.docker.network"
    value = "traefik"
  }
  labels {
    label = "traefik.http.routers.grafana.tls"
    value = "true"
  }
  labels {
    label = "traefik.http.routers.grafana.tls.certresolver"
    value = "letsencrypt"
  }
  labels {
    label = "traefik.http.routers.grafana.entrypoints"
    value = "websecure"
  }
  labels {
    label = "traefik.http.routers.grafana.rule"
    value = "Host(`${local.DOMAIN_GRAFANA}`)"
  }
  labels {
    label = "traefik.http.services.grafana.loadbalancer.server.port"
    value = "3000"
  }
  labels {
    label = "traefik.http.routers.grafana.middlewares"
    value = "microsoft@docker"
  }
}
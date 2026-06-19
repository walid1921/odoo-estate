resource "docker_container" "odoo" {
  name       = "${var.ENV_PREFIX}-odoo"
  image      = docker_image.odoo.image_id
  restart    = "unless-stopped"
  log_driver = local.loki_log_driver
  log_opts   = local.loki_log_opts
  env = [
    "DB_HOST=${local.POSTGRES_HOST}",
    "DB_PORT=${var.POSTGRES_PORT}",
    "DB_NAME=${var.POSTGRES_DB}",
    "DB_USER=${var.POSTGRES_USER}",
    "DB_PASSWORD=${data.onepassword_item.postgres_credentials.password}",
  ]
  volumes {
    container_path = "/root/.local/share/Odoo/filestore"
    volume_name    = docker_volume.odoo.name
  }
  volumes {
    container_path = "/root/.local/share/Odoo/sessions"
    volume_name    = docker_volume.odoo_sessions.name
  }
  networks_advanced {
    name = docker_network.odoo.name
  }
  networks_advanced {
    name = data.docker_network.traefik.name
  }
  labels {
    label = "traefik.enable"
    value = "true"
  }
  labels {
    label = "traefik.docker.network"
    value = "traefik"
  }
  labels {
    label = "traefik.http.routers.odoo_${var.ENV_PREFIX}.tls"
    value = "true"
  }
  labels {
    label = "traefik.http.routers.odoo_${var.ENV_PREFIX}.tls.certresolver"
    value = "letsencrypt"
  }
  labels {
    label = "traefik.http.routers.odoo_${var.ENV_PREFIX}.entrypoints"
    value = "websecure"
  }
  labels {
    label = "traefik.http.routers.odoo_${var.ENV_PREFIX}.rule"
    value = "Host(`${var.ODOO_SUB_DOMAIN}.${var.BASE_DOMAIN}`)"
  }
  labels {
    label = "traefik.http.routers.odoo_${var.ENV_PREFIX}.service"
    value = "odoo_${var.ENV_PREFIX}"
  }
  labels {
    label = "traefik.http.routers.odoo_secure_${var.ENV_PREFIX}.tls"
    value = "true"
  }
  labels {
    label = "traefik.http.routers.odoo_secure_${var.ENV_PREFIX}.tls.certresolver"
    value = "letsencrypt"
  }
  labels {
    label = "traefik.http.routers.odoo_secure_${var.ENV_PREFIX}.entrypoints"
    value = "websecure"
  }
  labels {
    label = "traefik.http.routers.odoo_secure_${var.ENV_PREFIX}.rule"
    value = "Host(`${var.ODOO_SUB_DOMAIN}.${var.BASE_DOMAIN}`) && PathPrefix(`/web/database`)"
  }
  labels {
    label = "traefik.http.routers.odoo_secure_${var.ENV_PREFIX}.service"
    value = "odoo_${var.ENV_PREFIX}"
  }
  labels {
    label = "traefik.http.routers.odoo_secure_${var.ENV_PREFIX}.middlewares"
    value = "microsoft@docker"
  }
  labels {
    label = "traefik.http.services.odoo_${var.ENV_PREFIX}.loadbalancer.server.port"
    value = "8069"
  }
}

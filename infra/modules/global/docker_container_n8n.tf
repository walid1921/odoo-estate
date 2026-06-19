resource "random_password" "postgres_root_password" {
  count   = var.ENABLE_N8N ? 1 : 0
  length  = 32
  special = true
}

resource "onepassword_item" "n8n_postgres_credentials" {
  count = var.ENABLE_N8N ? 1 : 0
  vault = data.onepassword_vault.deployment.uuid

  title    = "PostgreSQL N8N"
  tags     = ["postgres", "n8n"]
  category = "database"

  type     = "postgresql"
  hostname = local.N8N_POSTGRES_HOST
  port     = var.N8N_POSTGRES_PORT
  username = var.N8N_POSTGRES_USER
  password = random_password.postgres_root_password[0].result
  database = var.N8N_POSTGRES_DB
}

resource "docker_container" "postgres" {
  count      = var.ENABLE_N8N ? 1 : 0
  name       = local.N8N_POSTGRES_HOST
  image      = docker_image.postgres[0].name
  restart    = "unless-stopped"
  log_driver = local.loki_log_driver
  log_opts   = local.loki_log_opts
  env = [
    "POSTGRES_DB=${var.N8N_POSTGRES_DB}",
    "POSTGRES_USER=${var.N8N_POSTGRES_USER}",
    "POSTGRES_PASSWORD=${data.onepassword_item.n8n_postgres_credentials[0].password}",
  ]
  volumes {
    container_path = "/var/lib/postgresql"
    volume_name    = docker_volume.n8n_data[0].name
  }
  networks_advanced {
    name = docker_network.n8n[0].name
  }
  networks_advanced {
    name = docker_network.database.name
  }
}

resource "docker_container" "n8n" {
  count      = var.ENABLE_N8N ? 1 : 0
  image      = docker_image.n8n[0].image_id
  name       = "n8n"
  restart    = "unless-stopped"
  log_driver = local.loki_log_driver
  log_opts   = local.loki_log_opts
  volumes {
    volume_name    = docker_volume.n8n_data[0].name
    container_path = "/home/node/.n8n"
  }
  networks_advanced {
    name = docker_network.traefik.name
  }
  networks_advanced {
    name = docker_network.n8n[0].name
  }
  env = [
    "GENERIC_TIMEZONE=Europe/Berlin",
    "TZ=Europe/Berlin",
    "N8N_ENFORCE_SETTINGS_FILE_PERMISSIONS=true",
    "N8N_RUNNERS_ENABLED=true",
    "DB_TYPE=postgresdb",
    "DB_POSTGRESDB_HOST=${local.N8N_POSTGRES_HOST}",
    "DB_POSTGRESDB_DATABASE=${var.N8N_POSTGRES_DB}",
    "DB_POSTGRESDB_PORT=${var.N8N_POSTGRES_PORT}",
    "DB_POSTGRESDB_USER=${var.N8N_POSTGRES_USER}",
    "DB_POSTGRESDB_PASSWORD=${data.onepassword_item.n8n_postgres_credentials[0].password}",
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
    label = "traefik.http.routers.n8n.tls"
    value = "true"
  }
  labels {
    label = "traefik.http.routers.n8n.tls.certresolver"
    value = "letsencrypt"
  }
  labels {
    label = "traefik.http.routers.n8n.entrypoints"
    value = "websecure"
  }
  labels {
    label = "traefik.http.routers.n8n.rule"
    value = "Host(`${local.DOMAIN_N8N}`)"
  }
  labels {
    label = "traefik.http.services.n8n.loadbalancer.server.port"
    value = "5678"
  }
  labels {
    label = "traefik.http.routers.n8n.middlewares"
    value = "microsoft@docker"
  }
}

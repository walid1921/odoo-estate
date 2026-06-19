resource "random_password" "postgres_root_password" {
  length  = 32
  special = false
}


resource "onepassword_item" "postgres_credentials" {
  vault = data.onepassword_vault.deployment_vault.uuid

  title    = "PostgreSQL ${var.ENV_PREFIX} Odoo"
  tags     = ["postgres", "odoo"]
  category = "database"

  type     = "postgresql"
  hostname = local.POSTGRES_HOST
  port     = var.POSTGRES_PORT
  username = var.POSTGRES_USER
  password = random_password.postgres_root_password.result
  database = var.POSTGRES_DB
}

resource "docker_container" "postgres" {
  name       = local.POSTGRES_HOST
  image      = docker_image.postgres.name
  restart    = "unless-stopped"
  log_driver = local.loki_log_driver
  log_opts   = local.loki_log_opts
  env = [
    "POSTGRES_DB=${var.POSTGRES_DB}",
    "POSTGRES_USER=${var.POSTGRES_USER}",
    "POSTGRES_PASSWORD=${data.onepassword_item.postgres_credentials.password}",
  ]
  volumes {
    container_path = "/var/lib/postgresql"
    volume_name    = docker_volume.postgres.name
  }
  networks_advanced {
    name = docker_network.odoo.name
  }
  networks_advanced {
    name = data.docker_network.database.name
  }
}

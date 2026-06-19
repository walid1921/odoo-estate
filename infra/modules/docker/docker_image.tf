resource "docker_image" "postgres" {
  name = "pgvector/pgvector:pg18"
}

data "docker_registry_image" "odoo" {
  name = var.DOCKER_ODOO_IMAGE
}

resource "docker_image" "odoo" {
  name          = var.DOCKER_ODOO_IMAGE
  keep_locally  = false
  force_remove  = true
  pull_triggers = [data.docker_registry_image.odoo.sha256_digest]
}
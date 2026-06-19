resource "docker_volume" "postgres" {
  name = "${var.ENV_PREFIX}-postgres"
}

resource "docker_volume" "odoo" {
  name = "${var.ENV_PREFIX}-odoo-filestore"
}

resource "docker_volume" "odoo_sessions" {
  name = "${var.ENV_PREFIX}-odoo-sessions"
}


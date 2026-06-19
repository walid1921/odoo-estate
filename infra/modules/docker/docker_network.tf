resource "docker_network" "odoo" {
  name = "${var.ENV_PREFIX}-odoo"
}
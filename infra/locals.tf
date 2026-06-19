locals {
  OP_VAULT_NAME = "${var.PROJECT_NAME} Odoo Deployment"
  BASE_DOMAIN   = "${var.PROJECT_NAME}.${var.BASE_DOMAIN}"
  DOCKER_HOST   = var.DOCKER_HOST != "" ? var.DOCKER_HOST : "ssh://${var.DOCKER_HOST_USER}@${var.DOCKER_HOST_IP}"
}

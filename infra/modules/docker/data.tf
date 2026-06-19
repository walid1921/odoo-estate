data "onepassword_vault" "deployment_vault" {
  name = var.OP_VAULT_NAME
}

data "onepassword_item" "postgres_credentials" {
  vault = data.onepassword_vault.deployment_vault.uuid
  uuid  = onepassword_item.postgres_credentials.uuid
}

data "docker_network" "traefik" {
  name = var.NETWORK_TRAEFIK
}

data "docker_network" "database" {
  name = var.NETWORK_DATABASE
}

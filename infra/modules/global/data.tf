data "onepassword_vault" "deployment" {
  name = var.OP_VAULT_NAME
}

data "onepassword_item" "n8n_postgres_credentials" {
  count = var.ENABLE_N8N ? 1 : 0
  vault = data.onepassword_vault.deployment.uuid
  uuid  = onepassword_item.n8n_postgres_credentials[0].uuid
}
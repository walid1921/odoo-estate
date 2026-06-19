provider "docker" {
  host = local.DOCKER_HOST

  registry_auth {
    address  = var.DOCKER_REGISTRY
    username = var.DOCKER_REGISTRY_USER
    password = var.DOCKER_REGISTRY_PASSWORD
  }
}

provider "onepassword" {
  service_account_token = var.OP_SERVICE_ACCOUNT_TOKEN
}

provider "cloudflare" {
  api_token = var.CF_DNS_API_TOKEN
}
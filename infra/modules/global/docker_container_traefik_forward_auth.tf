resource "random_password" "traefik_forward_auth_secret" {
  length  = 32
  special = false
}


resource "onepassword_item" "traefik_forward_auth_credentials" {
  vault = data.onepassword_vault.deployment.uuid

  title    = "Traefik Forward Auth Secret"
  tags     = ["traefik", "entra", "odoo"]
  category = "password"

  password = random_password.traefik_forward_auth_secret.result
}

resource "docker_container" "traefik_forward_auth" {
  image   = docker_image.traefik_forward_auth.name
  name    = "traefik-entra-forward-auth"
  restart = "unless-stopped"
  networks_advanced {
    name = docker_network.traefik.name
  }
  log_driver = local.loki_log_driver
  log_opts   = local.loki_log_opts
  env = [
    "DEFAULT_PROVIDER=oidc",
    "PROVIDERS_OIDC_ISSUER_URL=${var.ENTRA_PROVIDERS_OIDC_ISSUER_URL}",
    "PROVIDERS_OIDC_CLIENT_ID=${var.ENTRA_PROVIDERS_OIDC_CLIENT_ID}",
    "PROVIDERS_OIDC_CLIENT_SECRET=${var.ENTRA_PROVIDERS_OIDC_CLIENT_SECRET}",
    "SECRET=${onepassword_item.traefik_forward_auth_credentials.password}",
    "AUTH_HOST=${local.DOMAIN_TRAEFIK_FWA}",
    "COOKIE_DOMAIN=${var.BASE_DOMAIN}"
  ]
  labels {
    label = "traefik.enable"
    value = "true"
  }
  labels {
    label = "traefik.http.routers.auth.rule"
    value = "Host(`${local.DOMAIN_TRAEFIK_FWA}`)"
  }
  labels {
    label = "traefik.http.routers.auth.entrypoints"
    value = "websecure"
  }
  labels {
    label = "traefik.http.routers.auth.tls"
    value = "true"
  }
  labels {
    label = "traefik.http.routers.auth.tls.certresolver"
    value = "letsencrypt"
  }
  labels {
    label = "traefik.http.routers.auth.service"
    value = "auth@docker"
  }
  labels {
    label = "traefik.http.services.auth.loadbalancer.server.port"
    value = "4181"
  }
  labels {
    label = "traefik.http.middlewares.microsoft.forwardauth.address"
    value = "http://traefik-entra-forward-auth:4181"
  }
  labels {
    label = "traefik.http.middlewares.microsoft.forwardauth.trustForwardHeader"
    value = "true"
  }
  labels {
    label = "traefik.http.middlewares.microsoft.forwardauth.authResponseHeaders"
    value = "X-Forwarded-User"
  }
  labels {
    label = "traefik.http.routers.auth.middlewares"
    value = "microsoft"
  }
}

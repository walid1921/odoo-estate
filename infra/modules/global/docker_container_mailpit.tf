resource "docker_container" "mailpit" {
  image   = docker_image.mailpit.name
  name    = "mailpit"
  restart = "unless-stopped"
  volumes {
    volume_name    = docker_volume.mailpit_data.name
    container_path = "/data"
  }
  networks_advanced {
    name = docker_network.traefik.name
  }
  log_driver = local.loki_log_driver
  log_opts   = local.loki_log_opts
  env = [
    "MP_MAXMESSAGES=5000",
    "MP_DATABASE=/data/mailpit.db",
    "MP_SMTP_AUTH_ACCEPT_ANY=1",
    "MP_SMTP_AUTH_ALLOW_INSECURE=1",
  ]
  labels {
    label = "traefik.enable"
    value = "true"
  }
  labels {
    label = "traefik.http.routers.mailpit.tls"
    value = "true"
  }
  labels {
    label = "traefik.http.routers.mailpit.tls.certresolver"
    value = "letsencrypt"
  }
  labels {
    label = "traefik.http.routers.mailpit.entrypoints"
    value = "websecure"
  }
  labels {
    label = "traefik.http.routers.mailpit.rule"
    value = "Host(`${local.DOMAIN_MAILPIT}`)"
  }
  labels {
    label = "traefik.http.services.mailpit.loadbalancer.server.port"
    value = "8025"
  }
  labels {
    label = "traefik.http.routers.mailpit.middlewares"
    value = "microsoft@docker"
  }
}

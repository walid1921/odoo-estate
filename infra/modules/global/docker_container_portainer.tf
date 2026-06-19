resource "docker_container" "portainer" {
  image   = docker_image.portainer.image_id
  name    = "portainer"
  restart = "unless-stopped"
  volumes {
    host_path      = "/var/run/docker.sock"
    container_path = "/var/run/docker.sock"
    read_only      = true
  }
  volumes {
    volume_name    = docker_volume.portainer_data.name
    container_path = "/data"
  }
  networks_advanced {
    name = docker_network.traefik.name
  }
  log_driver = local.loki_log_driver
  log_opts   = local.loki_log_opts
  labels {
    label = "traefik.enable"
    value = "true"
  }
  labels {
    label = "traefik.http.routers.portainer.tls"
    value = "true"
  }
  labels {
    label = "traefik.http.routers.portainer.tls.certresolver"
    value = "letsencrypt"
  }
  labels {
    label = "traefik.http.routers.portainer.entrypoints"
    value = "websecure"
  }
  labels {
    label = "traefik.http.routers.portainer.rule"
    value = "Host(`${local.DOMAIN_PORTAINER}`)"
  }
  labels {
    label = "traefik.http.services.portainer.loadbalancer.server.port"
    value = "9000"
  }
  labels {
    label = "traefik.http.routers.portainer.middlewares"
    value = "microsoft@docker"
  }
}

resource "docker_container" "traefik" {
  image   = docker_image.traefik.image_id
  name    = "traefik"
  restart = "unless-stopped"
  command = [
    "--entrypoints.web.address=:80",
    "--entrypoints.web.http.redirections.entrypoint.to=websecure",
    "--entrypoints.web.http.redirections.entrypoint.scheme=https",
    "--entrypoints.websecure.address=:443",
    "--certificatesresolvers.letsencrypt.acme.email=admin@tweecore.de",
    "--certificatesresolvers.letsencrypt.acme.storage=/var/traefik/acme/letsencrypt.json",
    "--certificatesresolvers.letsencrypt.acme.dnschallenge.provider=cloudflare",
    "--certificatesresolvers.letsencrypt.acme.dnschallenge.resolvers=1.1.1.1:53,8.8.8.8:53",
    "--providers.docker.endpoint=unix:///var/run/docker.sock",
    "--providers.docker.exposedbydefault=false",
    "--providers.file.directory=/etc/traefik/dynamic/",
    "--providers.file.watch=true",
    "--api.dashboard=true",
    "--api.insecure=true",
    "--entrypoints.metrics.address=:8082",
    "--metrics.prometheus=true",
    "--metrics.prometheus.entrypoint=metrics",
    "--metrics.prometheus.addentrypointslabels=true",
    "--metrics.prometheus.addrouterslabels=true",
    "--metrics.prometheus.addserviceslabels=true",
    "--log.level=DEBUG"
  ]
  ports {
    external = 443
    internal = 443
  }
  volumes {
    host_path      = "/var/run/docker.sock"
    container_path = "/var/run/docker.sock"
    read_only      = true
  }
  volumes {
    host_path      = "/var/traefik/acme/"
    container_path = "/var/traefik/acme/"
  }
  dynamic "upload" {
    for_each = var.TRAEFIK_PROXIES
    content {
      file = "/etc/traefik/dynamic/proxy-${upload.key}.yaml"
      content = yamlencode({
        http = {
          routers = {
            "proxy-${upload.key}" = {
              rule        = "Host(`${upload.value.host}`)"
              service     = "proxy-${upload.key}"
              entryPoints = ["websecure"]
              tls = {
                certResolver = "letsencrypt"
              }
              middlewares = ["microsoft@docker"]
            }
          }
          services = {
            "proxy-${upload.key}" = {
              loadBalancer = merge(
                {
                  servers = [
                    { url = "${upload.value.insecure ? "https" : "http"}://${upload.value.target}:${upload.value.port}" }
                  ]
                },
                upload.value.insecure ? { serversTransport = "insecure-${upload.key}" } : {}
              )
            }
          }
          serversTransports = upload.value.insecure ? {
            "insecure-${upload.key}" = {
              insecureSkipVerify = true
            }
          } : {}
        }
      })
    }
  }
  networks_advanced {
    name = docker_network.traefik.name
  }
  log_driver = local.loki_log_driver
  log_opts   = local.loki_log_opts
  env = [
    "CF_DNS_API_TOKEN=${var.CF_DNS_API_TOKEN}"
  ]
  labels {
    label = "traefik.enable"
    value = "true"
  }
  labels {
    label = "traefik.http.routers.traefik.tls"
    value = "true"
  }
  labels {
    label = "traefik.http.routers.traefik.tls.certresolver"
    value = "letsencrypt"
  }
  labels {
    label = "traefik.http.routers.traefik.entrypoints"
    value = "websecure"
  }
  labels {
    label = "traefik.http.routers.traefik.rule"
    value = "Host(`${local.DOMAIN_TRAEFIK}`)"
  }
  labels {
    label = "traefik.http.services.traefik.loadbalancer.server.port"
    value = "8080"
  }
  labels {
    label = "traefik.http.routers.traefik.middlewares"
    value = "microsoft@docker"
  }
}
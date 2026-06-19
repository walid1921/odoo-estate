locals {
  cname_records = var.ENABLE_CLOUDFLARE_DNS ? merge(
    {
      traefik   = local.DOMAIN_TRAEFIK
      fwa       = local.DOMAIN_TRAEFIK_FWA
      portainer = local.DOMAIN_PORTAINER
      mail      = local.DOMAIN_MAILPIT
    },
    var.ENABLE_N8N ? { n8n = local.DOMAIN_N8N } : {},
    var.ENABLE_GRAFANA ? { grafana = local.DOMAIN_GRAFANA } : {},
  ) : {}
}

resource "cloudflare_dns_record" "apex" {
  count = var.ENABLE_CLOUDFLARE_DNS ? 1 : 0

  zone_id = var.CF_ZONE_ID
  name    = var.BASE_DOMAIN
  type    = "A"
  content = var.DOCKER_HOST_IP
  ttl     = 1
  proxied = false
}

resource "cloudflare_dns_record" "host" {
  for_each = local.cname_records

  zone_id = var.CF_ZONE_ID
  name    = each.value
  type    = "CNAME"
  content = var.BASE_DOMAIN
  ttl     = 1
  proxied = false
}
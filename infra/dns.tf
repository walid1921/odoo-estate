data "cloudflare_zones" "main" {
  count = var.ENABLE_CLOUDFLARE_DNS ? 1 : 0
  name  = var.BASE_DOMAIN
}

locals {
  CF_ZONE_ID = var.ENABLE_CLOUDFLARE_DNS ? data.cloudflare_zones.main[0].result[0].id : ""
}
resource "cloudflare_dns_record" "odoo" {
  count = var.ENABLE_CLOUDFLARE_DNS ? 1 : 0

  zone_id = var.CF_ZONE_ID
  name    = "${var.ODOO_SUB_DOMAIN}.${var.BASE_DOMAIN}"
  type    = "CNAME"
  content = var.BASE_DOMAIN
  ttl     = 1
  proxied = false
}
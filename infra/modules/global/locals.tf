locals {
  loki_log_driver = var.ENABLE_GRAFANA ? "loki" : "json-file"
  loki_log_opts = var.ENABLE_GRAFANA ? {
    "loki-url"        = "http://127.0.0.1:3100/loki/api/v1/push"
    "loki-batch-size" = "400"
    "loki-retries"    = "3"
  } : {}

  N8N_POSTGRES_HOST     = "n8n-postgres"
  ZABBIX_PROXY_HOST     = "zabbix-proxy"
  ZABBIX_PROXY_DB_HOST  = "zabbix-proxy-db"
  GRAFANA_POSTGRES_HOST = "grafana-postgres"
  DOMAIN_TRAEFIK        = "traefik.${var.BASE_DOMAIN}"
  DOMAIN_TRAEFIK_FWA    = "fwa.${var.BASE_DOMAIN}"
  DOMAIN_PORTAINER      = "portainer.${var.BASE_DOMAIN}"
  DOMAIN_MAILPIT        = "mail.${var.BASE_DOMAIN}"
  DOMAIN_N8N            = "n8n.${var.BASE_DOMAIN}"
  DOMAIN_GRAFANA        = "grafana.${var.BASE_DOMAIN}"
}

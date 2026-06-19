locals {
  POSTGRES_HOST   = "${var.ENV_PREFIX}-postgres"
  loki_log_driver = var.ENABLE_GRAFANA ? "loki" : "json-file"
  loki_log_opts = var.ENABLE_GRAFANA ? {
    "loki-url"        = "http://127.0.0.1:3100/loki/api/v1/push"
    "loki-batch-size" = "400"
    "loki-retries"    = "3"
  } : {}
}
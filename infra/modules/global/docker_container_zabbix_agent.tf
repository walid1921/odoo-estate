resource "docker_container" "zabbix_agent" {
  count      = var.ENABLE_ZABBIX_AGENT ? 1 : 0
  image      = docker_image.zabbix_agent[0].name
  name       = "zabbix-agent"
  restart    = "unless-stopped"
  privileged = true
  log_driver = local.loki_log_driver
  log_opts   = local.loki_log_opts
  env = [
    "ZBX_HOSTNAME=${var.BASE_DOMAIN}",
    "ZBX_SERVER_HOST=${var.ENABLE_ZABBIX_PROXY ? local.ZABBIX_PROXY_HOST : var.ZABBIX_SERVER_HOST}",
    "ZBX_SERVER_PORT=10051",
    "ZBX_ACTIVE_ALLOW=${var.ZABBIX_AGENT_ACTIVE ? "true" : "false"}",
  ]
  dynamic "networks_advanced" {
    for_each = var.ENABLE_ZABBIX_PROXY ? [1] : []
    content {
      name = docker_network.zabbix[0].name
    }
  }
  ports {
    internal = 10050
    external = 10050
  }
  volumes {
    host_path      = "/proc"
    container_path = "/host/proc"
    read_only      = true
  }
  volumes {
    host_path      = "/sys"
    container_path = "/host/sys"
    read_only      = true
  }
  volumes {
    host_path      = "/"
    container_path = "/rootfs"
    read_only      = true
  }
  volumes {
    host_path      = "/var/run/docker.sock"
    container_path = "/var/run/docker.sock"
    read_only      = true
  }
  volumes {
    host_path      = "/etc/passwd"
    container_path = "/etc/passwd"
    read_only      = true
  }
  volumes {
    host_path      = "/etc/group"
    container_path = "/etc/group"
    read_only      = true
  }
}
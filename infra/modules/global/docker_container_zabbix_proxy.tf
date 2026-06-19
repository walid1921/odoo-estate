resource "random_password" "zabbix_proxy_db_password" {
  count   = var.ENABLE_ZABBIX_PROXY ? 1 : 0
  length  = 32
  special = false
}

resource "onepassword_item" "zabbix_proxy_db_password" {
  count = var.ENABLE_ZABBIX_PROXY ? 1 : 0
  vault = data.onepassword_vault.deployment.uuid

  title    = "Zabbix Proxy DB Password"
  tags     = ["odoo", "zabbix", "database"]
  category = "database"

  type     = "mysql"
  hostname = local.ZABBIX_PROXY_DB_HOST
  port     = "3306"
  username = var.ZABBIX_PROXY_DB_USER
  password = random_password.zabbix_proxy_db_password[0].result
  database = var.ZABBIX_PROXY_DB_NAME
}

resource "random_password" "zabbix_proxy_db_root_password" {
  count   = var.ENABLE_ZABBIX_PROXY ? 1 : 0
  length  = 32
  special = false
}

resource "onepassword_item" "zabbix_proxy_db_root_password" {
  count = var.ENABLE_ZABBIX_PROXY ? 1 : 0
  vault = data.onepassword_vault.deployment.uuid

  title    = "Zabbix Proxy DB root Password"
  tags     = ["odoo", "zabbix", "database"]
  category = "database"

  type     = "mysql"
  hostname = local.ZABBIX_PROXY_DB_HOST
  port     = "3306"
  username = "root"
  password = random_password.zabbix_proxy_db_root_password[0].result
  database = var.ZABBIX_PROXY_DB_NAME
}

resource "docker_container" "zabbix_proxy" {
  count      = var.ENABLE_ZABBIX_PROXY ? 1 : 0
  image      = docker_image.zabbix_proxy[0].name
  name       = local.ZABBIX_PROXY_HOST
  restart    = "unless-stopped"
  log_driver = local.loki_log_driver
  log_opts   = local.loki_log_opts
  env = [
    "DB_SERVER_HOST=${local.ZABBIX_PROXY_DB_HOST}",
    "DB_SERVER_PORT=3306",
    "MYSQL_USER=${var.ZABBIX_PROXY_DB_USER}",
    "MYSQL_PASSWORD=${random_password.zabbix_proxy_db_password[0].result}",
    "MYSQL_DATABASE=${var.ZABBIX_PROXY_DB_NAME}",
    "ZBX_PROXYMODE=0",
    "ZBX_SERVER_HOST=${var.ZABBIX_SERVER_HOST}",
    "ZBX_HOSTNAME=zabbix-proxy.${var.BASE_DOMAIN}",
  ]
  networks_advanced {
    name = docker_network.zabbix[0].name
  }
  ports {
    internal = 10051
    external = 10051
  }
}

resource "docker_container" "zabbix_proxy_db" {
  count      = var.ENABLE_ZABBIX_PROXY ? 1 : 0
  image      = docker_image.mysql[0].name
  name       = local.ZABBIX_PROXY_DB_HOST
  restart    = "unless-stopped"
  log_driver = local.loki_log_driver
  log_opts   = local.loki_log_opts
  command = [
    "--character-set-server=utf8",
    "--collation-server=utf8_bin",
    "--default-authentication-plugin=mysql_native_password",
  ]
  env = [
    "MYSQL_ROOT_PASSWORD=${random_password.zabbix_proxy_db_root_password[0].result}",
    "MYSQL_DATABASE=${var.ZABBIX_PROXY_DB_NAME}",
    "MYSQL_USER=${var.ZABBIX_PROXY_DB_USER}",
    "MYSQL_PASSWORD=${random_password.zabbix_proxy_db_password[0].result}",
  ]
  networks_advanced {
    name = docker_network.zabbix[0].name
  }
  networks_advanced {
    name = docker_network.database.name
  }
  volumes {
    volume_name    = docker_volume.zabbix_proxy_db[0].name
    container_path = "/var/lib/mysql"
  }
}
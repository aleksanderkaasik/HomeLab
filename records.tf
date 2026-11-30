# DNS records
resource "dns_a_record_set" "proxmox" {
  zone = var.dns_zones["Main"]
  name = "proxmox"
  addresses = [
    var.proxmox_host
  ]
  ttl = 300
}

resource "dns_ptr_record" "proxmox_ptr" {
  zone = var.dns_zones["192.168.1.0"]
  name = split(".", var.proxmox_host)[3]
  ptr  = dns_a_record_set.proxmox.id
  ttl  = 300
}

resource "dns_a_record_set" "pki" {
  zone = var.dns_zones["Main"]
  name = "pki"
  addresses = [
    local.ips[tostring(module.infrastructure_servers["pki"].lxc_id)]
  ]
  ttl = 300
}

resource "dns_ptr_record" "pki_ptr" {
  zone = var.dns_zones["192.168.1.0"]
  name = split(".", local.ips[tostring(module.infrastructure_servers["pki"].lxc_id)])[3]
  ptr  = dns_a_record_set.pki.id
  ttl  = 300
}

resource "dns_a_record_set" "vault" {
  zone = var.dns_zones["Main"]
  name = "vault"
  addresses = [
    local.ips[tostring(module.application_servers["vaultwarden"].lxc_id)]
  ]
  ttl = 300
}

resource "dns_ptr_record" "vault_ptr" {
  zone = var.dns_zones["192.168.1.0"]
  name = split(".", local.ips[tostring(module.application_servers["vaultwarden"].lxc_id)])[3]
  ptr  = dns_a_record_set.vault.id
  ttl  = 300
}

resource "dns_a_record_set" "blog" {
  zone = var.dns_zones["Blog"]
  name = "aleksander"
  addresses = [
    local.ips[tostring(module.application_servers["wordpress"].lxc_id)]
  ]
  ttl = 300
}

resource "dns_ptr_record" "blog_ptr" {
  zone = var.dns_zones["192.168.1.0"]
  name = split(".", local.ips[tostring(module.application_servers["wordpress"].lxc_id)])[3]
  ptr  = dns_a_record_set.blog.id
  ttl  = 300
}

resource "dns_a_record_set" "panel" {
  zone = var.dns_zones["Main"]
  name = "game-panel"
  addresses = [
    local.ips[tostring(module.application_servers["panel"].lxc_id)]
  ]
  ttl = 300
}

resource "dns_ptr_record" "panel_ptr" {
  zone = var.dns_zones["192.168.1.0"]
  name = split(".", local.ips[tostring(module.application_servers["panel"].lxc_id)])[3]
  ptr  = dns_a_record_set.panel.id
  ttl  = 300
}

resource "dns_a_record_set" "wing" {
  zone = var.dns_zones["Main"]
  name = "wing"
  addresses = [
    local.ips[tostring(module.application_servers["wing"].lxc_id)]
  ]
  ttl = 300
}

resource "dns_ptr_record" "wing_ptr" {
  zone = var.dns_zones["192.168.1.0"]
  name = split(".", local.ips[tostring(module.application_servers["wing"].lxc_id)])[3]
  ptr  = dns_a_record_set.wing.id
  ttl  = 300
}

resource "dns_a_record_set" "zabbix" {
  zone = var.dns_zones["Main"]
  name = "monitor"
  addresses = [
    local.ips[tostring(module.infrastructure_servers["zabbix"].lxc_id)]
  ]
  ttl = 300
}

resource "dns_ptr_record" "zabbix_ptr" {
  zone = var.dns_zones["192.168.1.0"]
  name = split(".", local.ips[tostring(module.infrastructure_servers["zabbix"].lxc_id)])[3]
  ptr  = dns_a_record_set.zabbix.id
  ttl  = 300
}

resource "dns_a_record_set" "cloud" {
  zone = var.dns_zones["Main"]
  name = "cloud"
  addresses = [
    local.ips[tostring(module.application_servers["nextcloud"].lxc_id)]
  ]
  ttl = 300
}

resource "dns_ptr_record" "cloud_ptr" {
  zone = var.dns_zones["192.168.1.0"]
  name = split(".", local.ips[tostring(module.application_servers["nextcloud"].lxc_id)])[3]
  ptr  = dns_a_record_set.cloud.id
  ttl  = 300
}

resource "dns_a_record_set" "game_proxy" {
  for_each = toset([
    "vanilla",
    "zombiesky",
    "zombiepack",
    "zombieskytest",
    "aeropack",
    "aerotest",
    "pz",
    "flyingonepiece"
  ])
  zone = var.dns_zones["Main"]
  name = each.value
  addresses = [
    local.ips[tostring(module.infrastructure_servers["haproxy"].lxc_id)]
  ]
  ttl = 300
}

# Cloudflare records
resource "cloudflare_dns_record" "Main_origin" {
  zone_id = var.zones["Main"]
  name    = "@"
  ttl     = 1
  type    = "A"
  comment = "Domain verification record"
  content = local.home_ip
  proxied = false
}

resource "cloudflare_dns_record" "cloud" {
  zone_id = var.zones["Main"]
  name    = "cloud"
  ttl     = 1
  type    = "CNAME"
  comment = "Domain verification record"
  content = cloudflare_dns_record.Main_origin.name
  proxied = false
}

resource "cloudflare_dns_record" "vault" {
  zone_id = var.zones["Main"]
  name    = "vault"
  ttl     = 1
  type    = "CNAME"
  comment = "Domain verification record"
  content = cloudflare_dns_record.Main_origin.name
  proxied = false
}

resource "cloudflare_dns_record" "gamepanel" {
  zone_id = var.zones["Main"]
  name    = "game-panel"
  ttl     = 1
  type    = "CNAME"
  comment = "Domain verification record"
  content = cloudflare_dns_record.Main_origin.name
  proxied = false
}

resource "cloudflare_dns_record" "blog_origin" {
  zone_id = var.zones["Blog"]
  name    = "@"
  ttl     = 1
  type    = "A"
  comment = "Domain verification record"
  content = local.home_ip
  proxied = false
}

resource "cloudflare_dns_record" "MainBlog" {
  zone_id = var.zones["Blog"]
  name    = "aleksander"
  ttl     = 1
  type    = "CNAME"
  comment = "Domain verification record"
  content = cloudflare_dns_record.blog_origin.name
  proxied = false
}

resource "cloudflare_dns_record" "wing" {
  zone_id = var.zones["Main"]
  name    = "wing"
  ttl     = 1
  type    = "CNAME"
  comment = "Domain verification record"
  content = cloudflare_dns_record.Main_origin.name
  proxied = false
}

resource "cloudflare_dns_record" "game_proxy" {
  for_each = toset([
    "vanilla",
    "zombiesky",
    "zombiepack",
    "zombieskytest",
    "aeropack",
    "aerotest",
    "pz",
    "flyingonepiece"
  ])
  zone_id = var.zones["Main"]
  name    = each.value
  ttl     = 1
  type    = "CNAME"
  comment = "Domain verification record"
  content = cloudflare_dns_record.Main_origin.name
  proxied = false
}

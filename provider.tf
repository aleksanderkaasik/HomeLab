terraform {
  required_providers {
    proxmox = {
      source  = "Telmate/proxmox"
      version = "3.0.2-rc10"
    }

    dns = {
      source  = "hashicorp/dns"
      version = "3.6.2"
    }

    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "5.25.0"
    }
  }
}

provider "proxmox" {
  pm_api_url = "https://${var.proxmox_host}:8006/api2/json"
  # pm_api_token_id     = var.proxmox_api_token_id
  # pm_api_token_secret = var.proxmox_api_token_secret
  pm_tls_insecure = var.proxmox_node_tls_insecure
  pm_user         = var.proxmox_user
  pm_password     = var.proxmox_password
}

provider "dns" {
  update {
    server        = var.dns_server_host
    key_name      = var.tsig_key_name
    key_algorithm = var.tsig_key_algorithm
    key_secret    = var.tsig_key_secret
  }
}

provider "cloudflare" {
  api_token = var.cloudflare_dns_api_token
}

data "http" "my_ip" {
  url = "https://ifconfig.me/ip"
}

data "external" "lxc_vmids" {
  program = [
    "bash", "${path.module}/scripts/getting_ip_or_vmid_from_proxmox.sh",
    "${var.proxmox_host}",
    "${var.proxmox_api_token_id}",
    "${var.proxmox_api_token_secret}",
    "${var.proxmox_node_name}"
  ]
}

data "external" "ips" {
  for_each = toset([for id in local.lxc_vmids : tostring(id)])

  program = [
    "bash", "${path.module}/scripts/getting_ip_or_vmid_from_proxmox.sh",
    "${var.proxmox_host}",
    "${var.proxmox_api_token_id}",
    "${var.proxmox_api_token_secret}",
    "${var.proxmox_node_name}",
    "${each.value}"
  ]
}

locals {
  home_ip   = trimspace(data.http.my_ip.response_body)
  lxc_vmids = sort(jsondecode(data.external.lxc_vmids.result.vmids))
  ips = {
    for vmid, d in data.external.ips :
    vmid => d.result.ip
  }
}

module "database_servers" {
  source = "./modules/proxmox_lxc_container"
  for_each = {
    for name, config in var.servers : name => config if config.service_type == "database"
  }
  unprivileged      = each.value.unprivileged
  hostname          = each.key
  proxmox_node_name = var.proxmox_node_name
  memory            = each.value.memory
  cores             = each.value.cores
  disk_size         = each.value.disk_size
  server_tags       = each.value.server_tags

  public_ssh_key      = var.public_ssh_key
  proxmox_vm_password = var.proxmox_vm_password
  os_image            = var.os_image
}

module "application_servers" {
  source = "./modules/proxmox_lxc_container"
  for_each = {
    for name, config in var.servers : name => config if config.service_type == "application"
  }
  hostname          = each.key
  unprivileged      = each.value.unprivileged
  proxmox_node_name = var.proxmox_node_name
  memory            = each.value.memory
  cores             = each.value.cores
  disk_size         = each.value.disk_size
  server_tags       = each.value.server_tags
  disk_mounts       = each.value.disk_mounts

  public_ssh_key      = var.public_ssh_key
  proxmox_vm_password = var.proxmox_vm_password
  os_image            = var.os_image
}

module "infrastructure_servers" {
  source = "./modules/proxmox_lxc_container"
  for_each = {
    for name, config in var.servers : name => config if config.service_type == "intrastructure"
  }
  hostname          = each.key
  unprivileged      = each.value.unprivileged
  proxmox_node_name = var.proxmox_node_name
  memory            = each.value.memory
  cores             = each.value.cores
  disk_size         = each.value.disk_size
  server_tags       = each.value.server_tags

  public_ssh_key      = var.public_ssh_key
  proxmox_vm_password = var.proxmox_vm_password
  os_image            = var.os_image
}

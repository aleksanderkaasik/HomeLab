resource "proxmox_lxc" "this" {
  target_node     = var.proxmox_node_name
  hostname        = var.hostname
  ostemplate      = var.os_image
  password        = var.proxmox_vm_password
  unprivileged    = var.unprivileged
  start           = true
  cores           = var.cores
  memory          = var.memory
  tags            = var.server_tags
  ssh_public_keys = var.public_ssh_key
  onboot          = true

  network {
    name     = "eth0"
    bridge   = "vmbr0"
    ip       = "dhcp"
    firewall = false
  }

  features {
    fuse    = true
    nesting = true
  }

  rootfs {
    storage = "VM-Storage"
    size    = var.disk_size
  }

  dynamic "mountpoint" {
    for_each = var.disk_mounts
    content {
      key     = mountpoint.value.nkey
      slot    = mountpoint.value.slot
      storage = mountpoint.value.storage_name
      mp      = mountpoint.value.mp
      size    = mountpoint.value.size
    }
  }

  lifecycle {
    ignore_changes = [
      ostemplate,
      password,
      ssh_public_keys
    ]
  }
}
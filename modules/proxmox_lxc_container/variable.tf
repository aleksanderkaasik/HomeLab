variable "hostname" {
  type        = string
  description = "The hostname for the LXC container."
}

variable "cores" {
  type        = number
  default     = 1
  description = "The number of CPU cores to allocate to the LXC container."
}

variable "memory" {
  type        = number
  default     = 1024
  description = "The amount of RAM (in MB) to allocate to the LXC container."
}

variable "disk_size" {
  type        = string
  default     = "8G"
  description = "The size of the root filesystem for the LXC container. Specify in a format like 'nG' for n gigabytes. 'T' for terabytes, 'G' for gigabytes, 'M' for megabytes, etc."
}

variable "os_image" {
  type        = string
  description = "The OS image to use for the LXC container."
}

variable "proxmox_node_name" {
  type        = string
  description = "The name of the Proxmox node where the LXC container will be created."
}

variable "proxmox_vm_password" {
  type        = string
  description = "The password for the root user of the LXC container."
}

variable "public_ssh_key" {
  type        = string
  description = "The public SSH key for the LXC container."
}

variable "server_tags" {
  type        = string
  default     = ";"
  description = "The tag for the server."
}

variable "unprivileged" {
  type        = bool
  default     = true
  description = "Whether the LXC container should be unprivileged. Means that the container will run with user namespaces, providing an additional layer of security."
}

variable "disk_mounts" {
  type = list(object({
    nkey         = string
    slot         = number
    mp           = string
    storage_name = string
    size         = string
  }))
  description = "List of disk mount configurations for the LXC container. Each map should contain 'nkey', 'slot', and 'mp' keys."
  default     = []
}

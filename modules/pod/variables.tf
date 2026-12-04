variable "name" {
  type = string
}

variable "site_id" { type = number }
variable "tenant_id" { type = number }

variable "dns_zone" {
  type = string
}

variable "vlan_group_id" { type = number }
variable "roles" { type = map(map(number)) }

variable "racks" {
  type = map(object({
    prefix      = string
    vid         = number
    spine_ports = list(number)
  }))
}

variable "name" {
  type = string
}

variable "prefix" {
  type = string
}

variable "vid" { type = number }

variable "site" {
  type = object({
    site_id       = number
    location_id   = number
    tenant_id     = number
    dns_zone      = string
    panel_ids     = map(number)
    vlan_group_id = number
  })
}

variable "roles" { type = map(map(number)) }

variable "spine_ids" { type = map(number) }
variable "spine_ports" { type = list(number) }

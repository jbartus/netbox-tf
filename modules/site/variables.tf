variable "name" { type = string }

variable "facility" { type = string }
variable "description" { type = string }
variable "physical_address" { type = string }
variable "latitude" { type = string }
variable "longitude" { type = string }
variable "timezone" { type = string }

variable "image" {
  type    = string
  default = null
}

variable "site_group_id" { type = number }
variable "tenant_id" { type = number }

variable "dns_zone" { type = string }

variable "supernet" {
  type = string
}

variable "networking_prefix" { type = string }
variable "mgmt_prefix" { type = string }

variable "edge_location" {
  type = string
}

variable "pods" {
  type = map(object({
    racks = map(object({
      prefix      = string
      vid         = number
      spine_ports = list(number)
    }))
  }))
}

variable "ntp_servers" {
  type = list(string)
}

variable "roles" { type = map(map(number)) }

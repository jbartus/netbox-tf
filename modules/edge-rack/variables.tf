variable "name" {
  type = string
}

variable "site_id" { type = number }
variable "tenant_id" { type = number }

variable "location_name" {
  type = string
}

variable "roles" { type = map(map(number)) }

variable "device" {
  type = number
}

variable "part" {
  type = string
}

variable "bays" {
  type = list(string)
}

variable "draw" {
  type    = number
  default = null
}

data "netbox_module_types" "this" {
  filters = {
    part_number = [var.part]
  }
}

data "netbox_module_bay" "this" {
  for_each  = toset(var.bays)
  device_id = var.device
  name      = each.key
}

data "netbox_power_port_templates" "this" {
  filters = {
    module_type_id = [local.module_type.id]
  }
}

locals {
  module_type = one(data.netbox_module_types.this.results)
  template    = one(data.netbox_power_port_templates.this.results)
}

resource "netbox_module" "this" {
  for_each             = toset(var.bays)
  device_id            = var.device
  module_bay_id        = data.netbox_module_bay.this[each.key].id
  module_type_id       = local.module_type.id
  status               = "active"
  replicate_components = var.draw == null
}

resource "netbox_power_port" "this" {
  for_each       = var.draw == null ? toset([]) : toset(var.bays)
  device_id      = var.device
  module_id      = netbox_module.this[each.key].id
  name           = replace(local.template.name, "{module}", data.netbox_module_bay.this[each.key].position)
  type           = local.template.type
  maximum_draw   = local.template.maximum_draw
  allocated_draw = var.draw
}

output "power_ports" {
  value = { for p in netbox_power_port.this : p.name => p.id }
}

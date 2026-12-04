resource "netbox_vlan" "this" {
  name      = var.name
  vid       = var.vid
  site_id   = var.site.site_id
  group_id  = var.site.vlan_group_id
  role_id   = var.roles.ipam.compute
  tenant_id = var.site.tenant_id
  status    = "active"
}

resource "netbox_prefix" "this" {
  prefix     = var.prefix
  status     = "active"
  scope_id   = var.site.site_id
  vlan_id    = netbox_vlan.this.id
  role_id    = var.roles.ipam.compute
  tenant_id  = var.site.tenant_id
  scope_type = "dcim.site"
}

resource "netbox_ip_address" "gateway" {
  address     = "${local.gateway}/${local.mask}"
  status      = "reserved"
  tenant_id   = var.site.tenant_id
  description = "default gateway"
}

resource "netbox_ip_range" "dhcp" {
  start_address  = "${cidrhost(var.prefix, 2)}/${local.mask}"
  end_address    = "${cidrhost(var.prefix, 9)}/${local.mask}"
  status         = "active"
  role_id        = var.roles.ipam.compute
  tenant_id      = var.site.tenant_id
  mark_populated = true
  mark_utilized  = true
  description    = "dhcp pool"
}

resource "netbox_ip_range" "server" {
  start_address = "${cidrhost(var.prefix, 10)}/${local.mask}"
  end_address   = "${cidrhost(var.prefix, 99)}/${local.mask}"
  status        = "active"
  role_id       = var.roles.ipam.compute
  tenant_id     = var.site.tenant_id
  description   = "servers"
}

resource "netbox_ip_range" "ilo" {
  start_address = "${cidrhost(var.prefix, 100)}/${local.mask}"
  end_address   = "${cidrhost(var.prefix, 199)}/${local.mask}"
  status        = "active"
  role_id       = var.roles.ipam.compute
  tenant_id     = var.site.tenant_id
  description   = "ilos"
}

data "netbox_device_interface" "server_data" {
  count      = local.server_count
  depends_on = [module.server_nic]
  device_id  = netbox_device.server[count.index].id
  name       = "Ethernet/OCP1/1"
}

data "netbox_device_interface" "server_ilo" {
  count     = local.server_count
  device_id = netbox_device.server[count.index].id
  name      = "iLO"
}

locals {
  mask = split("/", var.prefix)[1]
}

resource "netbox_ip_address" "server" {
  count                = local.server_count
  address              = "${cidrhost(var.prefix, local.server_offset + count.index)}/${local.mask}"
  assigned_object_id   = data.netbox_device_interface.server_data[count.index].id
  status               = "active"
  tenant_id            = var.site.tenant_id
  dns_name             = "${netbox_device.server[count.index].name}.${var.site.dns_zone}"
  assigned_object_type = "dcim.interface"
}

resource "netbox_ip_address" "ilo" {
  count                = local.server_count
  address              = "${cidrhost(var.prefix, local.ilo_offset + count.index)}/${local.mask}"
  assigned_object_id   = data.netbox_device_interface.server_ilo[count.index].id
  status               = "active"
  tenant_id            = var.site.tenant_id
  dns_name             = "${netbox_device.server[count.index].name}-ilo.${var.site.dns_zone}"
  assigned_object_type = "dcim.interface"
}

resource "netbox_device_primary_ip4" "server" {
  count          = local.server_count
  device_id      = netbox_device.server[count.index].id
  primary_ip4_id = netbox_ip_address.server[count.index].id
}

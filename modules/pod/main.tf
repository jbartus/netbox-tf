data "netbox_rack_type" "rack" {
  slug = "apc-ar3355b2"
}

data "netbox_device_types" "spine" {
  filters = {
    slug = ["cisco-n9k-c9336c-fx2"]
  }
}

data "netbox_device_types" "pdu" {
  filters = {
    slug = ["apc-ap8965"]
  }
}

resource "netbox_location" "this" {
  name    = var.name
  site_id = var.site_id
  slug    = var.name
}

resource "netbox_power_panel" "this" {
  for_each = toset(["a", "b"])
  name     = "${var.name}-panel-${each.key}"
  site_id  = var.site_id
}

resource "netbox_rack" "net" {
  name         = "${var.name}-net"
  status       = "active"
  role_id      = var.roles.rack.fabric
  site_id      = var.site_id
  location_id  = netbox_location.this.id
  tenant_id    = var.tenant_id
  rack_type_id = data.netbox_rack_type.rack.id
}

resource "netbox_power_feed" "net" {
  for_each       = { a = "primary", b = "redundant" }
  name           = "${var.name}-net-${each.key}"
  power_panel_id = netbox_power_panel.this[each.key].id
  rack_id        = netbox_rack.net.id
  type           = each.value
  status         = "active"
  supply         = "ac"
  voltage        = 208
  amperage       = 30
  phase          = "three-phase"
}

resource "netbox_device" "net_pdu" {
  for_each       = toset(["a", "b"])
  name           = "${var.name}-net-pdu-${each.key}"
  rack_id        = netbox_rack.net.id
  device_type_id = one(data.netbox_device_types.pdu.results).id
  role_id        = var.roles.device.pdu
  site_id        = var.site_id
  location_id    = netbox_location.this.id
  tenant_id      = var.tenant_id
  status         = "active"
}

resource "netbox_device" "spine" {
  for_each       = { spine1 = 42, spine2 = 40 }
  name           = "${var.name}-${each.key}"
  rack_id        = netbox_rack.net.id
  device_type_id = one(data.netbox_device_types.spine.results).id
  role_id        = var.roles.device.spine
  site_id        = var.site_id
  location_id    = netbox_location.this.id
  face           = "front"
  position       = each.value
  tenant_id      = var.tenant_id
  status         = "active"
}

module "compute" {
  for_each = var.racks
  source   = "../compute-rack"

  name   = "${var.name}-${each.key}"
  prefix = each.value.prefix
  vid    = each.value.vid
  roles  = var.roles

  spine_ids = {
    spine1 = netbox_device.spine["spine1"].id
    spine2 = netbox_device.spine["spine2"].id
  }
  spine_ports = each.value.spine_ports

  site = {
    site_id       = var.site_id
    location_id   = netbox_location.this.id
    tenant_id     = var.tenant_id
    dns_zone      = var.dns_zone
    panel_ids     = { a = netbox_power_panel.this["a"].id, b = netbox_power_panel.this["b"].id }
    vlan_group_id = var.vlan_group_id
  }
}

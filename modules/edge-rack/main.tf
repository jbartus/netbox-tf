data "netbox_rack_type" "rack" {
  slug = "apc-ar3355b2"
}

data "netbox_device_types" "router" {
  filters = {
    slug = ["juniper-mx204"]
  }
}

data "netbox_device_types" "oob" {
  filters = {
    slug = ["cisco-c9300-48t"]
  }
}

data "netbox_device_types" "pdu" {
  filters = {
    slug = ["apc-ap8965"]
  }
}

resource "netbox_location" "this" {
  name    = var.location_name
  site_id = var.site_id
  slug    = replace(lower(var.location_name), " ", "-")
}

resource "netbox_power_panel" "this" {
  for_each = toset(["a", "b"])
  name     = "${var.name}-edge-panel-${each.key}"
  site_id  = var.site_id
}

resource "netbox_rack" "this" {
  name         = "${var.name}-edge"
  status       = "active"
  role_id      = var.roles.rack.edge
  site_id      = var.site_id
  location_id  = netbox_location.this.id
  tenant_id    = var.tenant_id
  rack_type_id = data.netbox_rack_type.rack.id
}

resource "netbox_power_feed" "this" {
  for_each       = { a = "primary", b = "redundant" }
  name           = "${var.name}-edge-${each.key}"
  power_panel_id = netbox_power_panel.this[each.key].id
  rack_id        = netbox_rack.this.id
  type           = each.value
  status         = "active"
  supply         = "ac"
  voltage        = 208
  amperage       = 30
  phase          = "three-phase"
}

resource "netbox_device" "pdu" {
  for_each       = toset(["a", "b"])
  name           = "${var.name}-edge-pdu-${each.key}"
  rack_id        = netbox_rack.this.id
  device_type_id = one(data.netbox_device_types.pdu.results).id
  role_id        = var.roles.device.pdu
  site_id        = var.site_id
  location_id    = netbox_location.this.id
  tenant_id      = var.tenant_id
  status         = "active"
}

resource "netbox_device" "rtr" {
  for_each       = { rtr1 = 44, rtr2 = 43 }
  name           = "${var.name}-edge-${each.key}"
  rack_id        = netbox_rack.this.id
  device_type_id = one(data.netbox_device_types.router.results).id
  role_id        = var.roles.device.router
  site_id        = var.site_id
  location_id    = netbox_location.this.id
  face           = "front"
  position       = each.value
  tenant_id      = var.tenant_id
  status         = "active"
}

resource "netbox_device" "oob" {
  name           = "${var.name}-edge-oob1"
  rack_id        = netbox_rack.this.id
  device_type_id = one(data.netbox_device_types.oob.results).id
  role_id        = var.roles.device.oob
  site_id        = var.site_id
  location_id    = netbox_location.this.id
  face           = "front"
  position       = 41
  tenant_id      = var.tenant_id
  status         = "active"
}

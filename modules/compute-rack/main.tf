locals {
  slots = [
    { u = 37, outlet = "power outlet 2" },
    { u = 36, outlet = "power outlet 3" },
    { u = 35, outlet = "power outlet 4" },
    { u = 34, outlet = "power outlet 5" },
    { u = 33, outlet = "power outlet 6" },
    { u = 32, outlet = "power outlet 7" },
    { u = 29, outlet = "power outlet 9" },
    { u = 28, outlet = "power outlet 10" },
    { u = 27, outlet = "power outlet 11" },
    { u = 26, outlet = "power outlet 12" },
    { u = 25, outlet = "power outlet 13" },
    { u = 24, outlet = "power outlet 14" },
    { u = 23, outlet = "power outlet 15" },
    { u = 20, outlet = "power outlet 17" },
    { u = 19, outlet = "power outlet 18" },
    { u = 18, outlet = "power outlet 19" },
    { u = 17, outlet = "power outlet 20" },
    { u = 16, outlet = "power outlet 21" },
    { u = 15, outlet = "power outlet 22" },
    { u = 14, outlet = "power outlet 23" },
  ]
  leaf_outlet  = "power outlet 1"
  server_count = length(local.slots)

  gateway       = cidrhost(var.prefix, 1)
  server_offset = 10
  ilo_offset    = 100
}

resource "netbox_rack" "this" {
  name         = var.name
  status       = "active"
  role_id      = var.roles.rack.compute
  site_id      = var.site.site_id
  location_id  = var.site.location_id
  tenant_id    = var.site.tenant_id
  rack_type_id = data.netbox_rack_type.rack.id
}

resource "netbox_power_feed" "this" {
  for_each       = { a = "primary", b = "redundant" }
  name           = "${var.name}-${each.key}"
  power_panel_id = var.site.panel_ids[each.key]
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
  name           = "${var.name}-pdu-${each.key}"
  rack_id        = netbox_rack.this.id
  device_type_id = one(data.netbox_device_types.pdu.results).id
  role_id        = var.roles.device.pdu
  site_id        = var.site.site_id
  location_id    = var.site.location_id
  tenant_id      = var.site.tenant_id
  status         = "active"
}

resource "netbox_device" "leaf" {
  name           = "${var.name}-leaf"
  rack_id        = netbox_rack.this.id
  device_type_id = one(data.netbox_device_types.leaf.results).id
  role_id        = var.roles.device.leaf
  site_id        = var.site.site_id
  location_id    = var.site.location_id
  face           = "front"
  position       = 40
  tenant_id      = var.site.tenant_id
  status         = "active"
}

resource "netbox_device" "server" {
  count          = local.server_count
  name           = format("%s-%02d", var.name, count.index + 1)
  rack_id        = netbox_rack.this.id
  device_type_id = one(data.netbox_device_types.server.results).id
  role_id        = var.roles.device.server
  site_id        = var.site.site_id
  location_id    = var.site.location_id
  face           = "front"
  position       = local.slots[count.index].u
  tenant_id      = var.site.tenant_id
  status         = "active"
}

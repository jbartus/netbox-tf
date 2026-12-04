data "netbox_power_port" "whip" {
  for_each  = netbox_device.pdu
  device_id = each.value.id
  name      = "power whip"
}

data "netbox_power_outlet" "leaf" {
  for_each  = netbox_device.pdu
  device_id = each.value.id
  name      = local.leaf_outlet
}

data "netbox_power_outlet" "server_a" {
  count     = local.server_count
  device_id = netbox_device.pdu["a"].id
  name      = local.slots[count.index].outlet
}

data "netbox_power_outlet" "server_b" {
  count     = local.server_count
  device_id = netbox_device.pdu["b"].id
  name      = local.slots[count.index].outlet
}

resource "netbox_cable" "whip" {
  for_each = netbox_power_feed.this
  status   = "connected"
  type     = "power"

  a_terminations = [{
    object_type = "dcim.powerport"
    object_id   = data.netbox_power_port.whip[each.key].id
  }]
  b_terminations = [{
    object_type = "dcim.powerfeed"
    object_id   = each.value.id
  }]
}

resource "netbox_cable" "leaf_psu" {
  for_each = { "1" = "a", "2" = "b" }
  status   = "connected"
  type     = "power"

  a_terminations = [{
    object_type = "dcim.powerport"
    object_id   = module.leaf_psu.power_ports["PSU${each.key}"]
  }]
  b_terminations = [{
    object_type = "dcim.poweroutlet"
    object_id   = data.netbox_power_outlet.leaf[each.value].id
  }]
}

resource "netbox_cable" "server_psu1" {
  count  = local.server_count
  status = "connected"
  type   = "power"

  a_terminations = [{
    object_type = "dcim.powerport"
    object_id   = module.server_psu[count.index].power_ports["PSU1"]
  }]
  b_terminations = [{
    object_type = "dcim.poweroutlet"
    object_id   = data.netbox_power_outlet.server_a[count.index].id
  }]
}

resource "netbox_cable" "server_psu2" {
  count  = local.server_count
  status = "connected"
  type   = "power"

  a_terminations = [{
    object_type = "dcim.powerport"
    object_id   = module.server_psu[count.index].power_ports["PSU2"]
  }]
  b_terminations = [{
    object_type = "dcim.poweroutlet"
    object_id   = data.netbox_power_outlet.server_b[count.index].id
  }]
}

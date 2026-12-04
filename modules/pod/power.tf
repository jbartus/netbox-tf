module "spine_psu" {
  for_each = netbox_device.spine
  source   = "../install"
  device   = each.value.id
  part     = "NXA-PAC-1100W-PE2"
  bays     = ["PS1", "PS2"]
  draw     = 400
}

data "netbox_power_port" "whip" {
  for_each  = netbox_device.net_pdu
  device_id = each.value.id
  name      = "power whip"
}

locals {
  spine_outlets = { spine1 = "power outlet 1", spine2 = "power outlet 9" }
}

data "netbox_power_outlet" "spine_a" {
  for_each  = netbox_device.spine
  device_id = netbox_device.net_pdu["a"].id
  name      = local.spine_outlets[each.key]
}

data "netbox_power_outlet" "spine_b" {
  for_each  = netbox_device.spine
  device_id = netbox_device.net_pdu["b"].id
  name      = local.spine_outlets[each.key]
}

resource "netbox_cable" "net_whip" {
  for_each = netbox_power_feed.net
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

resource "netbox_cable" "spine_psu_a" {
  for_each = netbox_device.spine
  status   = "connected"
  type     = "power"

  a_terminations = [{
    object_type = "dcim.powerport"
    object_id   = module.spine_psu[each.key].power_ports["PSU1"]
  }]
  b_terminations = [{
    object_type = "dcim.poweroutlet"
    object_id   = data.netbox_power_outlet.spine_a[each.key].id
  }]
}

resource "netbox_cable" "spine_psu_b" {
  for_each = netbox_device.spine
  status   = "connected"
  type     = "power"

  a_terminations = [{
    object_type = "dcim.powerport"
    object_id   = module.spine_psu[each.key].power_ports["PSU2"]
  }]
  b_terminations = [{
    object_type = "dcim.poweroutlet"
    object_id   = data.netbox_power_outlet.spine_b[each.key].id
  }]
}

locals {
  outlets = {
    rtr1 = "power outlet 1"
    rtr2 = "power outlet 2"
    oob1 = "power outlet 9"
  }
}

module "router_psu" {
  for_each = netbox_device.rtr
  source   = "../install"
  device   = each.value.id
  part     = "JPSU-650W-AC-AFO"
  bays     = ["Power Supply 0", "Power Supply 1"]
  draw     = 300
}

module "oob_psu" {
  source = "../install"
  device = netbox_device.oob.id
  part   = "PWR-C1-350WAC"
  bays   = ["PS-A", "PS-B"]
  draw   = 150
}

data "netbox_power_port" "whip" {
  for_each  = netbox_device.pdu
  device_id = each.value.id
  name      = "power whip"
}

data "netbox_power_outlet" "rtr_a" {
  for_each  = netbox_device.rtr
  device_id = netbox_device.pdu["a"].id
  name      = local.outlets[each.key]
}

data "netbox_power_outlet" "rtr_b" {
  for_each  = netbox_device.rtr
  device_id = netbox_device.pdu["b"].id
  name      = local.outlets[each.key]
}

data "netbox_power_outlet" "oob" {
  for_each  = netbox_device.pdu
  device_id = each.value.id
  name      = local.outlets["oob1"]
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

resource "netbox_cable" "rtr_psu_a" {
  for_each = netbox_device.rtr
  status   = "connected"
  type     = "power"

  a_terminations = [{
    object_type = "dcim.powerport"
    object_id   = module.router_psu[each.key].power_ports["PEM 0"]
  }]
  b_terminations = [{
    object_type = "dcim.poweroutlet"
    object_id   = data.netbox_power_outlet.rtr_a[each.key].id
  }]
}

resource "netbox_cable" "rtr_psu_b" {
  for_each = netbox_device.rtr
  status   = "connected"
  type     = "power"

  a_terminations = [{
    object_type = "dcim.powerport"
    object_id   = module.router_psu[each.key].power_ports["PEM 1"]
  }]
  b_terminations = [{
    object_type = "dcim.poweroutlet"
    object_id   = data.netbox_power_outlet.rtr_b[each.key].id
  }]
}

resource "netbox_cable" "oob_psu" {
  for_each = { "PS-A" = "a", "PS-B" = "b" }
  status   = "connected"
  type     = "power"

  a_terminations = [{
    object_type = "dcim.powerport"
    object_id   = module.oob_psu.power_ports[each.key]
  }]
  b_terminations = [{
    object_type = "dcim.poweroutlet"
    object_id   = data.netbox_power_outlet.oob[each.value].id
  }]
}

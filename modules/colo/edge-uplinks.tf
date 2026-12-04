data "netbox_device_interface" "edge_uplink" {
  for_each = {
    rtr1_et0    = { device = module.edge.router_ids["rtr1"], name = "et-0/0/0" }
    rtr1_et1    = { device = module.edge.router_ids["rtr1"], name = "et-0/0/1" }
    rtr2_et0    = { device = module.edge.router_ids["rtr2"], name = "et-0/0/0" }
    rtr2_et1    = { device = module.edge.router_ids["rtr2"], name = "et-0/0/1" }
    spine1_eth5 = { device = module.pod["pod1"].spine_ids["spine1"], name = "Ethernet1/5" }
    spine1_eth6 = { device = module.pod["pod1"].spine_ids["spine1"], name = "Ethernet1/6" }
    spine2_eth5 = { device = module.pod["pod1"].spine_ids["spine2"], name = "Ethernet1/5" }
    spine2_eth6 = { device = module.pod["pod1"].spine_ids["spine2"], name = "Ethernet1/6" }
  }
  device_id = each.value.device
  name      = each.value.name
}

resource "netbox_cable" "pod1_spine1_rtr1" {
  status = "connected"
  type   = "smf-os2"

  a_terminations = [{
    object_type = "dcim.interface"
    object_id   = data.netbox_device_interface.edge_uplink["rtr1_et0"].id
  }]
  b_terminations = [{
    object_type = "dcim.interface"
    object_id   = data.netbox_device_interface.edge_uplink["spine1_eth5"].id
  }]
}

resource "netbox_cable" "pod1_spine1_rtr2" {
  status = "connected"
  type   = "smf-os2"

  a_terminations = [{
    object_type = "dcim.interface"
    object_id   = data.netbox_device_interface.edge_uplink["rtr2_et0"].id
  }]
  b_terminations = [{
    object_type = "dcim.interface"
    object_id   = data.netbox_device_interface.edge_uplink["spine1_eth6"].id
  }]
}

resource "netbox_cable" "pod1_spine2_rtr1" {
  status = "connected"
  type   = "smf-os2"

  a_terminations = [{
    object_type = "dcim.interface"
    object_id   = data.netbox_device_interface.edge_uplink["rtr1_et1"].id
  }]
  b_terminations = [{
    object_type = "dcim.interface"
    object_id   = data.netbox_device_interface.edge_uplink["spine2_eth5"].id
  }]
}

resource "netbox_cable" "pod1_spine2_rtr2" {
  status = "connected"
  type   = "smf-os2"

  a_terminations = [{
    object_type = "dcim.interface"
    object_id   = data.netbox_device_interface.edge_uplink["rtr2_et1"].id
  }]
  b_terminations = [{
    object_type = "dcim.interface"
    object_id   = data.netbox_device_interface.edge_uplink["spine2_eth6"].id
  }]
}

data "netbox_device_interface" "leaf_data" {
  count     = local.server_count
  device_id = netbox_device.leaf.id
  name      = "Ethernet1/${count.index + 1}"
}

data "netbox_device_interface" "leaf_ilo" {
  count     = local.server_count
  device_id = netbox_device.leaf.id
  name      = "Ethernet1/${count.index + 21}"
}

resource "netbox_cable" "server_data" {
  count  = local.server_count
  status = "connected"
  type   = "dac-passive"

  a_terminations = [{
    object_type = "dcim.interface"
    object_id   = data.netbox_device_interface.server_data[count.index].id
  }]
  b_terminations = [{
    object_type = "dcim.interface"
    object_id   = data.netbox_device_interface.leaf_data[count.index].id
  }]
}

resource "netbox_cable" "server_ilo" {
  count  = local.server_count
  status = "connected"
  type   = "cat6"

  a_terminations = [{
    object_type = "dcim.interface"
    object_id   = data.netbox_device_interface.server_ilo[count.index].id
  }]
  b_terminations = [{
    object_type = "dcim.interface"
    object_id   = data.netbox_device_interface.leaf_ilo[count.index].id
  }]
}

locals {
  uplinks = {
    "Ethernet1/49" = { spine = "spine1", port = var.spine_ports[0] }
    "Ethernet1/50" = { spine = "spine1", port = var.spine_ports[1] }
    "Ethernet1/51" = { spine = "spine2", port = var.spine_ports[0] }
    "Ethernet1/52" = { spine = "spine2", port = var.spine_ports[1] }
  }
}

data "netbox_device_interface" "leaf_uplink" {
  for_each  = local.uplinks
  device_id = netbox_device.leaf.id
  name      = each.key
}

data "netbox_device_interface" "spine_uplink" {
  for_each  = local.uplinks
  device_id = var.spine_ids[each.value.spine]
  name      = "Ethernet1/${each.value.port}"
}

resource "netbox_cable" "uplink" {
  for_each = local.uplinks
  status   = "connected"
  type     = "mmf-om4"

  a_terminations = [{
    object_type = "dcim.interface"
    object_id   = data.netbox_device_interface.leaf_uplink[each.key].id
  }]
  b_terminations = [{
    object_type = "dcim.interface"
    object_id   = data.netbox_device_interface.spine_uplink[each.key].id
  }]
}

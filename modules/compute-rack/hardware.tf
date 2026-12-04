data "netbox_device_types" "server" {
  filters = {
    slug = ["hpe-proliant-dl360-gen11"]
  }
}

data "netbox_device_types" "pdu" {
  filters = {
    slug = ["apc-ap8965"]
  }
}

data "netbox_device_types" "leaf" {
  filters = {
    slug = ["cisco-n9k-c93180yc-fx3"]
  }
}

data "netbox_rack_type" "rack" {
  slug = "apc-ar3355b2"
}

module "server_psu" {
  count  = local.server_count
  source = "../install"
  device = netbox_device.server[count.index].id
  part   = "P38995-B21"
  bays   = ["PSU1", "PSU2"]
  draw   = 300
}

module "server_nic" {
  count  = local.server_count
  source = "../install"
  device = netbox_device.server[count.index].id
  part   = "P42044-B21"
  bays   = ["OCP1"]
}

module "leaf_psu" {
  source = "../install"
  device = netbox_device.leaf.id
  part   = "NXA-PAC-650W-PE"
  bays   = ["PS1", "PS2"]
  draw   = 350
}

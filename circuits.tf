resource "netbox_circuit_type" "epl" {
  name = "Ethernet Private Line"
  slug = "epl"
}

resource "netbox_circuit_type" "internet" {
  name = "Internet"
  slug = "internet"
}

resource "netbox_provider" "cogent" {
  name = "Cogent"
  slug = "cogent"
}

resource "netbox_circuit" "ewr_jfk" {
  cid         = "1-300123456"
  description = "ewr<->jfk"
  provider_id = netbox_provider.cogent.id
  type_id     = netbox_circuit_type.epl.id
  status      = "active"
  tenant_id   = netbox_tenant.vaulter.id
}

resource "netbox_circuit_termination" "ewr_jfk_a" {
  circuit_id       = netbox_circuit.ewr_jfk.id
  term_side        = "A"
  termination_id   = module.ewr.site_id
  port_speed       = 10000000
  termination_type = "dcim.site"
}

resource "netbox_circuit_termination" "ewr_jfk_z" {
  circuit_id       = netbox_circuit.ewr_jfk.id
  term_side        = "Z"
  termination_id   = module.jfk.site_id
  port_speed       = 10000000
  termination_type = "dcim.site"
}

resource "netbox_provider" "zayo" {
  name = "Zayo"
  slug = "zayo"
}

resource "netbox_circuit" "ewr_internet" {
  cid         = "OGKR/123456//ZYO"
  description = "165 halsey internet"
  provider_id = netbox_provider.zayo.id
  type_id     = netbox_circuit_type.internet.id
  status      = "active"
  tenant_id   = netbox_tenant.vaulter.id
}

resource "netbox_circuit_termination" "ewr_internet_a" {
  circuit_id       = netbox_circuit.ewr_internet.id
  term_side        = "A"
  termination_id   = module.ewr.site_id
  port_speed       = 1000000
  termination_type = "dcim.site"
}

resource "netbox_provider" "att" {
  name = "AT&T"
  slug = "att"
}

resource "netbox_circuit" "jfk_internet" {
  cid         = "ASE-4821637-NY"
  description = "375 pearl internet"
  provider_id = netbox_provider.att.id
  type_id     = netbox_circuit_type.internet.id
  status      = "active"
  tenant_id   = netbox_tenant.vaulter.id
}

resource "netbox_circuit_termination" "jfk_internet_a" {
  circuit_id       = netbox_circuit.jfk_internet.id
  term_side        = "A"
  termination_id   = module.jfk.site_id
  port_speed       = 1000000
  termination_type = "dcim.site"
}

resource "netbox_provider" "comcast" {
  name = "Comcast"
  slug = "comcast"
}

resource "netbox_circuit" "hq_internet" {
  cid         = "12.KQGS.487213"
  description = "hq internet"
  provider_id = netbox_provider.comcast.id
  type_id     = netbox_circuit_type.internet.id
  status      = "active"
  tenant_id   = netbox_tenant.vaulter.id
}

resource "netbox_circuit_termination" "hq_internet_a" {
  circuit_id       = netbox_circuit.hq_internet.id
  term_side        = "A"
  termination_id   = netbox_site.hq.id
  port_speed       = 500000
  termination_type = "dcim.site"
}

data "netbox_device_interface" "handoff" {
  for_each = {
    ewr_rtr1 = module.ewr.router_ids["rtr1"]
    ewr_rtr2 = module.ewr.router_ids["rtr2"]
    jfk_rtr1 = module.jfk.router_ids["rtr1"]
    jfk_rtr2 = module.jfk.router_ids["rtr2"]
  }
  device_id = each.value
  name      = "xe-0/1/0"
}

resource "netbox_cable" "ewr_internet_handoff" {
  status = "connected"
  type   = "smf-os2"

  a_terminations = [{
    object_type = "circuits.circuittermination"
    object_id   = netbox_circuit_termination.ewr_internet_a.id
  }]
  b_terminations = [{
    object_type = "dcim.interface"
    object_id   = data.netbox_device_interface.handoff["ewr_rtr1"].id
  }]
}

resource "netbox_cable" "ewr_epl_handoff" {
  status = "connected"
  type   = "smf-os2"

  a_terminations = [{
    object_type = "circuits.circuittermination"
    object_id   = netbox_circuit_termination.ewr_jfk_a.id
  }]
  b_terminations = [{
    object_type = "dcim.interface"
    object_id   = data.netbox_device_interface.handoff["ewr_rtr2"].id
  }]
}

resource "netbox_cable" "jfk_internet_handoff" {
  status = "connected"
  type   = "smf-os2"

  a_terminations = [{
    object_type = "circuits.circuittermination"
    object_id   = netbox_circuit_termination.jfk_internet_a.id
  }]
  b_terminations = [{
    object_type = "dcim.interface"
    object_id   = data.netbox_device_interface.handoff["jfk_rtr1"].id
  }]
}

resource "netbox_cable" "jfk_epl_handoff" {
  status = "connected"
  type   = "smf-os2"

  a_terminations = [{
    object_type = "circuits.circuittermination"
    object_id   = netbox_circuit_termination.ewr_jfk_z.id
  }]
  b_terminations = [{
    object_type = "dcim.interface"
    object_id   = data.netbox_device_interface.handoff["jfk_rtr2"].id
  }]
}

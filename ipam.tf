resource "netbox_prefix" "ewr_internet" {
  prefix      = "64.125.196.24/30"
  status      = "active"
  scope_id    = module.ewr.site_id
  tenant_id   = netbox_tenant.vaulter.id
  description = "Zayo uplink transit"
  scope_type  = "dcim.site"
}

resource "netbox_ip_address" "ewr_internet_gw" {
  address     = "64.125.196.25/30"
  status      = "active"
  tenant_id   = netbox_tenant.vaulter.id
  description = "Zayo upstream gateway / default route"
}

resource "netbox_ip_address" "ewr_cpe_outside" {
  address              = "64.125.196.26/30"
  assigned_object_id   = data.netbox_device_interface.handoff["ewr_rtr1"].id
  status               = "active"
  tenant_id            = netbox_tenant.vaulter.id
  description          = "165 Halsey CPE outside interface"
  assigned_object_type = "dcim.interface"
}

resource "netbox_prefix" "jfk_internet" {
  prefix      = "12.185.44.72/30"
  status      = "active"
  scope_id    = module.jfk.site_id
  tenant_id   = netbox_tenant.vaulter.id
  description = "AT&T uplink transit"
  scope_type  = "dcim.site"
}

resource "netbox_ip_address" "jfk_internet_gw" {
  address     = "12.185.44.73/30"
  status      = "active"
  tenant_id   = netbox_tenant.vaulter.id
  description = "AT&T upstream gateway / default route"
}

resource "netbox_ip_address" "jfk_cpe_outside" {
  address              = "12.185.44.74/30"
  assigned_object_id   = data.netbox_device_interface.handoff["jfk_rtr1"].id
  status               = "active"
  tenant_id            = netbox_tenant.vaulter.id
  description          = "375 Pearl CPE outside interface"
  assigned_object_type = "dcim.interface"
}

resource "netbox_prefix" "hq_internet" {
  prefix      = "96.114.212.184/30"
  status      = "active"
  scope_id    = netbox_site.hq.id
  tenant_id   = netbox_tenant.vaulter.id
  description = "Comcast uplink transit"
  scope_type  = "dcim.site"
}

resource "netbox_ip_address" "hq_internet_gw" {
  address     = "96.114.212.185/30"
  status      = "active"
  tenant_id   = netbox_tenant.vaulter.id
  description = "Comcast upstream gateway / default route"
}

resource "netbox_ip_address" "hq_cpe_outside" {
  address     = "96.114.212.186/30"
  status      = "reserved"
  tenant_id   = netbox_tenant.vaulter.id
  description = "HQ CPE outside interface"
}

resource "netbox_prefix" "hq" {
  prefix      = "10.3.0.0/16"
  status      = "container"
  scope_id    = netbox_site.hq.id
  tenant_id   = netbox_tenant.vaulter.id
  description = "HQ"
  scope_type  = "dcim.site"
}

resource "netbox_prefix" "hq_mgmt" {
  prefix      = "10.3.2.0/24"
  status      = "active"
  scope_id    = netbox_site.hq.id
  tenant_id   = netbox_tenant.vaulter.id
  role_id     = netbox_role.mgmt.id
  description = "hq switch management"
  scope_type  = "dcim.site"
}

resource "netbox_prefix" "hq_cameras" {
  prefix      = "10.3.20.0/24"
  status      = "active"
  scope_id    = netbox_site.hq.id
  tenant_id   = netbox_tenant.vaulter.id
  description = "hq cameras"
  scope_type  = "dcim.site"
}

resource "netbox_device_primary_ip4" "ewr_rtr1" {
  device_id      = module.ewr.router_ids["rtr1"]
  primary_ip4_id = netbox_ip_address.ewr_cpe_outside.id
}

resource "netbox_device_primary_ip4" "jfk_rtr1" {
  device_id      = module.jfk.router_ids["rtr1"]
  primary_ip4_id = netbox_ip_address.jfk_cpe_outside.id
}

resource "netbox_prefix" "backbone" {
  prefix      = "10.0.0.0/24"
  status      = "container"
  tenant_id   = netbox_tenant.vaulter.id
  role_id     = netbox_role.networking.id
  description = "inter-site point-to-point links"
}

resource "netbox_prefix" "ewr_jfk_epl" {
  prefix      = "10.0.0.0/30"
  status      = "active"
  tenant_id   = netbox_tenant.vaulter.id
  role_id     = netbox_role.networking.id
  description = "ewr<->jfk EPL"
}

resource "netbox_ip_address" "ewr_epl" {
  address              = "10.0.0.1/30"
  assigned_object_id   = data.netbox_device_interface.handoff["ewr_rtr2"].id
  status               = "active"
  tenant_id            = netbox_tenant.vaulter.id
  description          = "ewr<->jfk EPL, ewr end"
  assigned_object_type = "dcim.interface"
}

resource "netbox_ip_address" "jfk_epl" {
  address              = "10.0.0.2/30"
  assigned_object_id   = data.netbox_device_interface.handoff["jfk_rtr2"].id
  status               = "active"
  tenant_id            = netbox_tenant.vaulter.id
  description          = "ewr<->jfk EPL, jfk end"
  assigned_object_type = "dcim.interface"
}

resource "netbox_device_primary_ip4" "ewr_rtr2" {
  device_id      = module.ewr.router_ids["rtr2"]
  primary_ip4_id = netbox_ip_address.ewr_epl.id
}

resource "netbox_device_primary_ip4" "jfk_rtr2" {
  device_id      = module.jfk.router_ids["rtr2"]
  primary_ip4_id = netbox_ip_address.jfk_epl.id
}

resource "netbox_role" "networking" {
  name = "Networking"
  slug = "networking"
}

resource "netbox_role" "mgmt" {
  name = "Management"
  slug = "mgmt"
}

resource "netbox_role" "compute" {
  name = "Compute"
  slug = "compute"
}

resource "netbox_rir" "rfc1918" {
  name       = "RFC 1918"
  slug       = "rfc1918"
  is_private = true
}

resource "netbox_aggregate" "rfc1918" {
  prefix      = "10.0.0.0/8"
  rir_id      = netbox_rir.rfc1918.id
  tenant_id   = netbox_tenant.vaulter.id
  description = "private address space"
}

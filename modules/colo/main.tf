resource "netbox_site" "this" {
  name             = upper(var.name)
  facility         = var.facility
  group_id         = var.site_group_id
  tenant_id        = var.tenant_id
  description      = var.description
  time_zone        = var.timezone
  physical_address = var.physical_address
  latitude         = var.latitude
  longitude        = var.longitude
  slug             = var.name
}

resource "netbox_vlan_group" "this" {
  name       = upper(var.name)
  slug       = var.name
  scope_type = "dcim.site"
  scope_id   = netbox_site.this.id
  vid_ranges = [[100, 399]]
}

resource "netbox_prefix" "supernet" {
  prefix      = var.supernet
  status      = "container"
  scope_id    = netbox_site.this.id
  tenant_id   = var.tenant_id
  description = upper(var.name)
  scope_type  = "dcim.site"
}

resource "netbox_vlan" "site" {
  for_each = {
    networking = { vid = 100, prefix = var.networking_prefix, role = var.roles.ipam.networking }
    mgmt       = { vid = 200, prefix = var.mgmt_prefix, role = var.roles.ipam.mgmt }
  }
  name      = each.key
  vid       = each.value.vid
  site_id   = netbox_site.this.id
  group_id  = netbox_vlan_group.this.id
  role_id   = each.value.role
  tenant_id = var.tenant_id
  status    = "active"
}

resource "netbox_prefix" "site" {
  for_each = {
    networking = { prefix = var.networking_prefix, role = var.roles.ipam.networking }
    mgmt       = { prefix = var.mgmt_prefix, role = var.roles.ipam.mgmt }
  }
  prefix     = each.value.prefix
  status     = "active"
  scope_id   = netbox_site.this.id
  vlan_id    = netbox_vlan.site[each.key].id
  role_id    = each.value.role
  tenant_id  = var.tenant_id
  scope_type = "dcim.site"
}

resource "netbox_image_attachment" "this" {
  count       = var.image == null ? 0 : 1
  object_type = "dcim.site"
  object_id   = netbox_site.this.id
  image       = "${path.root}/${var.image}"
}

resource "netbox_config_context" "ntp" {
  name     = "${var.name}-ntp"
  site_ids = [netbox_site.this.id]
  data = jsonencode({
    ntp_servers = var.ntp_servers
  })
}

module "edge" {
  source = "../edge-rack"

  name          = var.name
  site_id       = netbox_site.this.id
  tenant_id     = var.tenant_id
  location_name = var.edge_location
  roles         = var.roles
}

module "pod" {
  for_each = var.pods
  source   = "../pod"

  name      = "${var.name}-${each.key}"
  site_id   = netbox_site.this.id
  tenant_id = var.tenant_id
  dns_zone  = var.dns_zone

  vlan_group_id = netbox_vlan_group.this.id
  roles         = var.roles
  racks         = each.value.racks


}

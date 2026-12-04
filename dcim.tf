resource "netbox_site" "hq" {
  name             = "Headquarters"
  tenant_id        = netbox_tenant.vaulter.id
  time_zone        = "America/New_York"
  physical_address = "209 Elizabeth St, New York, NY 10012"
  latitude         = "40.722790"
  longitude        = "-73.994690"
  slug             = "headquarters"
}

data "netbox_rack_type" "hq" {
  slug       = "apc-ar3355b2"
  depends_on = [terraform_data.ndx_import]
}

resource "netbox_rack" "hq" {
  name         = "hq-rack1"
  status       = "active"
  site_id      = netbox_site.hq.id
  tenant_id    = netbox_tenant.vaulter.id
  rack_type_id = data.netbox_rack_type.hq.id
}

resource "netbox_device_role" "distribution" {
  name  = "distribution"
  color = "2196f3"
  slug  = "distribution"
}

resource "netbox_device_role" "access" {
  name  = "access"
  color = "4caf50"
  slug  = "access"
}

resource "netbox_device_role" "patch_panel" {
  name  = "patch panel"
  color = "9e9e9e"
  slug  = "patch-panel"
}

resource "netbox_device_role" "camera" {
  name  = "camera"
  color = "ffc107"
  slug  = "camera"
}

resource "netbox_site_group" "datacenter" {
  name = "Data Centers"
  slug = "data-centers"
}

resource "netbox_device_role" "server" {
  name  = "server"
  color = "8bc34a"
  slug  = "server"
}

resource "netbox_device_role" "pdu" {
  name  = "PDU"
  color = "ff9800"
  slug  = "pdu"
}

resource "netbox_device_role" "leaf" {
  name  = "leaf"
  color = "00bcd4"
  slug  = "leaf"
}

resource "netbox_device_role" "router" {
  name  = "router"
  color = "9c27b0"
  slug  = "router"
}

resource "netbox_device_role" "spine" {
  name  = "spine"
  color = "3f51b5"
  slug  = "spine"
}

resource "netbox_device_role" "oob" {
  name  = "oob"
  color = "607d8b"
  slug  = "oob"
}

resource "netbox_rack_role" "fabric" {
  name  = "Fabric"
  color = "4caf50"
  slug  = "fabric"
}

resource "netbox_rack_role" "edge" {
  name  = "Edge"
  color = "e91e63"
  slug  = "edge"
}

resource "netbox_rack_role" "compute" {
  name  = "Compute"
  color = "2196f3"
  slug  = "compute"
}

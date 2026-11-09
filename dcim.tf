resource "netbox_site" "hq" {
  name             = "Headquarters"
  tenant_id        = netbox_tenant.vaulter.id
  timezone         = "America/New_York"
  physical_address = "209 Elizabeth St, New York, NY 10012"
  latitude         = "40.722790"
  longitude        = "-73.994690"
}

# hq's office network is the import demo: the devices and cables come from a spreadsheet, so only the
# rack and roles they land in live here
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
  name      = "distribution"
  color_hex = "2196f3"
}

resource "netbox_device_role" "access" {
  name      = "access"
  color_hex = "4caf50"
}

resource "netbox_device_role" "patch_panel" {
  name      = "patch panel"
  color_hex = "9e9e9e"
}

resource "netbox_device_role" "camera" {
  name      = "camera"
  color_hex = "ffc107"
}

resource "netbox_site_group" "datacenter" {
  name = "Data Centers"
}

resource "netbox_device_role" "server" {
  name      = "server"
  color_hex = "8bc34a"
}

resource "netbox_device_role" "pdu" {
  name      = "PDU"
  color_hex = "ff9800"
}

resource "netbox_device_role" "leaf" {
  name      = "leaf"
  color_hex = "00bcd4"
}

resource "netbox_device_role" "router" {
  name      = "router"
  color_hex = "9c27b0"
}

resource "netbox_device_role" "spine" {
  name      = "spine"
  color_hex = "3f51b5"
}

resource "netbox_device_role" "oob" {
  name      = "oob"
  color_hex = "607d8b"
}

resource "netbox_rack_role" "fabric" {
  name      = "Fabric"
  color_hex = "4caf50"
}

resource "netbox_rack_role" "edge" {
  name      = "Edge"
  color_hex = "e91e63"
}

resource "netbox_rack_role" "compute" {
  name      = "Compute"
  color_hex = "2196f3"
}

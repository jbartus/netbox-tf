locals {
  roles = {
    device = {
      server = netbox_device_role.server.id
      pdu    = netbox_device_role.pdu.id
      leaf   = netbox_device_role.leaf.id
      router = netbox_device_role.router.id
      spine  = netbox_device_role.spine.id
      oob    = netbox_device_role.oob.id
    }
    rack = {
      fabric  = netbox_rack_role.fabric.id
      edge    = netbox_rack_role.edge.id
      compute = netbox_rack_role.compute.id
    }
    ipam = {
      networking = netbox_role.networking.id
      mgmt       = netbox_role.mgmt.id
      compute    = netbox_role.compute.id
    }
  }
}

module "ewr" {
  source     = "./modules/colo"
  depends_on = [terraform_data.ndx_import]

  name             = "ewr"
  facility         = "165 Halsey"
  description      = "https://www.165halsey.com"
  physical_address = "165 Halsey Street, Newark, NJ 07102"
  latitude         = "40.736906"
  longitude        = "-74.173213"
  timezone         = "America/New_York"
  dns_zone         = "ewr.vaulter.net"
  image            = "images/165-Halsey-St-Newark-NJ-Building.jpg"

  supernet          = "10.1.0.0/16"
  networking_prefix = "10.1.1.0/24"
  mgmt_prefix       = "10.1.2.0/24"
  edge_location     = "MMR2"
  ntp_servers       = ["0.pool.ntp.org", "1.pool.ntp.org"]

  pods = {
    pod1 = {
      racks = {
        r1 = { prefix = "10.1.16.0/24", vid = 316, spine_ports = [1, 2] }
        r2 = { prefix = "10.1.17.0/24", vid = 317, spine_ports = [3, 4] }
      }
    }
  }

  tenant_id     = netbox_tenant.vaulter.id
  site_group_id = netbox_site_group.datacenter.id
  roles         = local.roles
}

module "jfk" {
  source     = "./modules/colo"
  depends_on = [terraform_data.ndx_import]

  name             = "jfk"
  facility         = "375 Pearl"
  description      = "https://375pearl.com"
  physical_address = "375 Pearl St, New York, NY 10038"
  latitude         = "40.710945"
  longitude        = "-74.001178"
  timezone         = "America/New_York"
  dns_zone         = "jfk.vaulter.net"
  image            = "images/verizon-building.jpg"

  supernet          = "10.2.0.0/16"
  networking_prefix = "10.2.1.0/24"
  mgmt_prefix       = "10.2.2.0/24"
  edge_location     = "30th Floor"
  ntp_servers       = ["2.pool.ntp.org", "3.pool.ntp.org"]

  pods = {
    pod1 = {
      racks = {
        r1 = { prefix = "10.2.16.0/24", vid = 316, spine_ports = [1, 2] }
        r2 = { prefix = "10.2.17.0/24", vid = 317, spine_ports = [3, 4] }
      }
    }
  }

  tenant_id     = netbox_tenant.vaulter.id
  site_group_id = netbox_site_group.datacenter.id
  roles         = local.roles
}

resource "terraform_data" "floorplans" {
  depends_on       = [module.ewr, module.jfk]
  triggers_replace = [for f in fileset(path.root, "floorplans/*.{json,png}") : filemd5(f)]

  provisioner "local-exec" {
    command     = "for f in ${path.root}/floorplans/*.json; do ${path.root}/scripts/apply-floorplan.sh \"$f\"; done"
    environment = { NETBOX_URL = var.netbox_server_url, NETBOX_TOKEN = var.netbox_api_token }
  }
}

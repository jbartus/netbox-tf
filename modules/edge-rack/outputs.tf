output "router_ids" {
  value = {
    rtr1 = netbox_device.rtr["rtr1"].id
    rtr2 = netbox_device.rtr["rtr2"].id
  }
}

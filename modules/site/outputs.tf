output "site_id" {
  value = netbox_site.this.id
}

output "router_ids" {
  value = module.edge.router_ids
}

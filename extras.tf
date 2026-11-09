resource "netbox_config_template" "ios_ntp" {
  name          = "ios-ntp"
  template_code = "{% for ntp in ntp_servers %}\nntp server {{ ntp }}\n{% endfor %}"
}

resource "netbox_config_template" "ios_xe" {
  name          = "ios-xe"
  template_code = <<-EOT
    hostname {{ device.name }}
    !
    service timestamps debug datetime msec
    service timestamps log datetime msec
    service password-encryption
    !
    {% for ntp in ntp_servers -%}
    ntp server {{ ntp }}
    {% endfor -%}
    !
    logging buffered 64000
    spanning-tree mode rapid-pvst
    spanning-tree portfast default
    !
    {% for iface in device.interfaces.all() if not iface.mgmt_only and iface.type != "cisco-stackwise" -%}
    interface {{ iface.name }}
    {% if iface.description %} description {{ iface.description }}
    {% endif %} {{ "no shutdown" if iface.enabled else "shutdown" }}
    !
    {% endfor -%}
    banner motd ^Authorized access only^
    !
    end
  EOT
}

# prefixes as a plain csv, the shape a dhcp/ipam import usually wants
locals {
  subnets_export = {
    name         = "Subnets CSV"
    object_types = ["ipam.prefix"]
    # plain text in the browser rather than a download, so there is something to look at
    mime_type      = "text/plain"
    file_extension = "csv"
    as_attachment  = false
    template_code  = <<-EOT
      network,prefix_length,description,site
      {% for p in queryset %}{{ p.prefix.network }},{{ p.prefix.prefixlen }},{{ p.description }},{{ p.scope.name if p.scope else "" }}
      {% endfor %}
    EOT
  }
}

# no export templates in the tf provider, but there is a rest api
resource "terraform_data" "subnets_export" {
  input            = local.subnets_export
  triggers_replace = local.subnets_export

  provisioner "local-exec" {
    interpreter = ["/bin/bash", "-c"]
    command     = <<-EOT
      set -euo pipefail
      auth="Authorization: Token ${var.netbox_api_token}"
      base="${var.netbox_server_url}/api/extras/export-templates/"
      # a changed template replaces this resource, and names are unique, so drop the old one first
      for id in $(curl -sS --fail-with-body -G -H "$auth" "$base" --data-urlencode 'name=${self.input.name}' | jq -r '.results[].id'); do
        curl -sS --fail-with-body -X DELETE -H "$auth" "$base$id/"
      done
      curl -sS --fail-with-body -X POST "$base" \
        -H "Authorization: Token ${var.netbox_api_token}" -H "Content-Type: application/json" \
        -d '${jsonencode(self.input)}' >/dev/null
    EOT
  }
}

resource "netbox_config_context" "hq_ntp" {
  name  = "hq-ntp"
  sites = [netbox_site.hq.id]
  data = jsonencode({
    ntp_servers = ["time1.google.com", "time2.google.com"]
  })
}

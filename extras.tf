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

resource "netbox_export_template" "subnets" {
  name           = "Subnets CSV"
  object_types   = ["ipam.prefix"]
  mime_type      = "text/plain"
  file_extension = "csv"
  as_attachment  = false
  template_code  = <<-EOT
    network,prefix_length,description,site
    {% for p in queryset %}{{ p.prefix.network }},{{ p.prefix.prefixlen }},{{ p.description }},{{ p.scope.name if p.scope else "" }}
    {% endfor %}
  EOT
}

resource "netbox_config_context" "hq_ntp" {
  name     = "hq-ntp"
  site_ids = [netbox_site.hq.id]
  data = jsonencode({
    ntp_servers = ["time1.google.com", "time2.google.com"]
  })
}

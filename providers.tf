terraform {
  required_providers {
    netbox = {
      source = "netboxlabs/netbox"
    }
  }
}

variable "netbox_server_url" {
  type = string
}

variable "netbox_api_token" {
  type      = string
  sensitive = true
}

provider "netbox" {
  server_url           = var.netbox_server_url
  api_token            = var.netbox_api_token
  allow_insecure_https = true
  request_timeout      = 60
}

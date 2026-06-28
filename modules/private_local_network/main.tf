####################################
# Gateway IP local                  #
####################################

locals {
  # cidrhost(prefix, -2) = last usable host (e.g. .254 for a /24; -1 is broadcast)
  gateway_ip = var.gateway_position == "first" ? cidrhost(netbox_available_prefix.this.prefix, 1) : cidrhost(netbox_available_prefix.this.prefix, -2)
}

####################################
# Netbox – VLAN                     #
####################################

data "netbox_vlan_group" "group" {
  slug = var.netbox_vlan_group_slug
}

resource "netbox_available_vlan" "vlan" {
  group_id = data.netbox_vlan_group.group.id
  name     = var.name
  status   = "active"
}

####################################
# Netbox – Prefix                   #
####################################

data "netbox_prefix" "parent" {
  prefix = var.netbox_parent_prefix
}

resource "netbox_available_prefix" "this" {
  parent_prefix_id = data.netbox_prefix.parent.id
  prefix_length    = var.netbox_prefix_length
  status           = "active"
  description      = "Subnet for ${var.name} created by Terraform"
  vlan_id          = netbox_available_vlan.vlan.id

  lifecycle {
    ignore_changes = [custom_fields]
  }
}

####################################
# Netbox – Gateway IP               #
####################################

resource "netbox_ip_address" "gateway" {
  ip_address  = "${local.gateway_ip}/32"
  description = "Gateway for ${var.name} created by Terraform"
  status      = "active"

  lifecycle {
    ignore_changes = [custom_fields]
  }
}

####################################
# Xen Orchestra – Network           #
####################################

data "xenorchestra_pool" "default" {
  name_label = var.xo_pool_name
}

resource "xenorchestra_network" "this" {
  pool_id           = data.xenorchestra_pool.default.id
  name_label        = "[${netbox_available_vlan.vlan.vid}] ${var.name}"
  name_description  = "${var.name} network created by Terraform"
  vlan              = netbox_available_vlan.vlan.vid
  source_pif_device = var.xo_source_pif_device
}

####################################
# RouterOS – VLAN plumbing          #
####################################

resource "routeros_interface_bridge_vlan" "this" {
  bridge   = var.bridge_name
  vlan_ids = [netbox_available_vlan.vlan.vid]
  tagged   = var.tagged_interfaces
  untagged = var.untagged_interfaces
  comment  = var.name
}

resource "routeros_interface_vlan" "this" {
  interface = var.bridge_name
  name      = "vlan${netbox_available_vlan.vlan.vid}"
  vlan_id   = netbox_available_vlan.vlan.vid
  comment   = var.name
}

resource "routeros_ip_address" "gateway" {
  address   = "${local.gateway_ip}/${var.netbox_prefix_length}"
  interface = routeros_interface_vlan.this.name
  network   = cidrhost(netbox_available_prefix.this.prefix, 0)
}

####################################
# RouterOS – DHCP server            #
####################################

resource "routeros_ip_pool" "this" {
  name   = "lan-${netbox_available_vlan.vlan.vid}-pool"
  ranges = ["${cidrhost(netbox_available_prefix.this.prefix, var.dhcp_pool_start)}-${cidrhost(netbox_available_prefix.this.prefix, var.dhcp_pool_end)}"]
}

resource "routeros_ip_dhcp_server_network" "this" {
  address    = netbox_available_prefix.this.prefix
  gateway    = local.gateway_ip
  dns_server = var.dns_servers
  ntp_server = var.ntp_servers
  domain     = var.domain
  comment    = var.name
}

resource "routeros_ip_dhcp_server" "this" {
  name         = "lan-${netbox_available_vlan.vlan.vid}-dhcp"
  interface    = routeros_interface_vlan.this.name
  address_pool = routeros_ip_pool.this.name
}

####################################
# RouterOS – Firewall               #
####################################

resource "routeros_ip_firewall_addr_list" "subnet" {
  address = netbox_available_prefix.this.prefix
  list    = "lan-${netbox_available_vlan.vlan.vid}-subnet"
}

data "routeros_ip_firewall" "default_rules" {
  rules {
    filter = {
      chain   = "forward"
      comment = "[TF] Drop invalid connections"
    }
  }
}

resource "routeros_ip_firewall_filter" "internet_access" {
  action             = "accept"
  chain              = "forward"
  comment            = "${var.name} access to the internet"
  src_address_list   = routeros_ip_firewall_addr_list.subnet.list
  out_interface_list = "WAN"
  place_before       = data.routeros_ip_firewall.default_rules.rules[0].id
}

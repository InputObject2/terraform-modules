output "vlan_id" {
  description = "The VLAN ID allocated for this network."
  value       = netbox_available_vlan.vlan.vid
}

output "network_uuid" {
  description = "UUID of the XenOrchestra network."
  value       = xenorchestra_network.this.id
}

output "network_name" {
  description = "Display name of the XenOrchestra network."
  value       = xenorchestra_network.this.name_label
}

output "network_cidr" {
  description = "CIDR of the allocated subnet."
  value       = netbox_available_prefix.this.prefix
}

output "gateway_ip" {
  description = "IP address of the gateway."
  value       = local.gateway_ip
}

output "dhcp_server_name" {
  description = "Name of the RouterOS DHCP server (needed to create static leases in a composing module)."
  value       = routeros_ip_dhcp_server.this.name
}

output "prefix_length" {
  description = "Prefix length of the allocated subnet (e.g. 24)."
  value       = var.netbox_prefix_length
}

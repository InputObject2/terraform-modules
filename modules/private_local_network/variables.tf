####################################
# Mandatory variables               #
####################################

variable "name" {
  description = "Human-readable name for this network (used in Netbox descriptions, RouterOS comments, and XO labels)"
  type        = string
}

####################################
# Netbox variables                  #
####################################

variable "netbox_vlan_group_slug" {
  description = "Slug of the Netbox VLAN group to allocate a VLAN from"
  type        = string
}

variable "netbox_parent_prefix" {
  description = "Parent prefix in Netbox from which a subnet will be allocated"
  type        = string
}

variable "netbox_prefix_length" {
  description = "Prefix length for the allocated subnet"
  type        = number
  default     = 24
}

####################################
# IP layout variables               #
####################################

variable "gateway_position" {
  description = "Which end of the subnet to use for the gateway: 'first' (.1) or 'last' (.254 for a /24)."
  type        = string
  default     = "first"
  validation {
    condition     = contains(["first", "last"], var.gateway_position)
    error_message = "gateway_position must be either 'first' or 'last'."
  }
}

variable "dhcp_pool_start" {
  description = "First host number in the subnet for the dynamic DHCP pool"
  type        = number
  default     = 100
}

variable "dhcp_pool_end" {
  description = "Last host number in the subnet for the dynamic DHCP pool"
  type        = number
  default     = 200
}

####################################
# RouterOS variables                #
####################################

variable "bridge_name" {
  description = "Name of the RouterOS bridge interface the VLAN lives on"
  type        = string
  default     = "bridge-lan"
}

variable "tagged_interfaces" {
  description = "RouterOS interfaces to tag with the new VLAN"
  type        = list(string)
  default     = ["sfp-sfpplus1", "bridge-lan"]
}

variable "untagged_interfaces" {
  description = "RouterOS interfaces to untag with the new VLAN"
  type        = list(string)
  default     = []
}

variable "dns_servers" {
  description = "DNS servers advertised to DHCP clients"
  type        = list(string)
  default     = ["10.222.0.12", "10.222.0.13", "10.222.0.14"]
}

variable "ntp_servers" {
  description = "NTP servers advertised to DHCP clients"
  type        = list(string)
  default     = ["10.222.0.18", "10.222.0.19"]
}

variable "domain" {
  description = "Domain name advertised to DHCP clients (option 15)"
  type        = string
  default     = null
}

####################################
# Xen Orchestra variables           #
####################################

variable "xo_pool_name" {
  description = "Name of the Xen Orchestra pool to create the network in"
  type        = string
  default     = "Minis"
}

variable "xo_source_pif_device" {
  description = "Physical interface (PIF) device to attach the XO network to"
  type        = string
  default     = "eth1"
}

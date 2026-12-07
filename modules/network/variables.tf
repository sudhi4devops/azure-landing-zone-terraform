variable "name_prefix" {
  description = "Prefix used for every resource name, e.g. lz-dev"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group that holds the network resources"
  type        = string
}

variable "hub_address_space" {
  description = "CIDR block for the hub VNet"
  type        = string
}

variable "hub_subnets" {
  description = "Subnets inside the hub VNet (name => CIDR)"
  type        = map(string)
}

variable "spokes" {
  description = "Spoke VNets, each with its own address space and subnets"
  type = map(object({
    address_space = string
    subnets       = map(string)
  }))
}

variable "tags" {
  description = "Tags applied to every resource"
  type        = map(string)
  default     = {}
}

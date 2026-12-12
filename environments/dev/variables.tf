variable "environment" {
  description = "Environment name (dev, prod)"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "qatarcentral"
}

variable "alert_email" {
  description = "Where platform alerts are sent"
  type        = string
}

variable "admin_source_cidr" {
  description = "CIDR allowed to reach the bastion/jump subnet (office or VPN range)"
  type        = string
}

variable "log_retention_days" {
  description = "Log Analytics retention in days"
  type        = number
}

variable "hub_address_space" {
  description = "Hub VNet CIDR"
  type        = string
}

variable "hub_subnets" {
  description = "Hub subnets (name => CIDR)"
  type        = map(string)
}

variable "spokes" {
  description = "Spoke VNets and their subnets"
  type = map(object({
    address_space = string
    subnets       = map(string)
  }))
}

variable "enable_bastion" {
  description = "Deploy Azure Bastion (Standard) in the hub; when true, SSH to the web subnet is allowed only from AzureBastionSubnet"
  type        = bool
  default     = false
}

variable "bastion_scale_units" {
  description = "Bastion scale units (2-50) when enable_bastion is true"
  type        = number
  default     = 2
}

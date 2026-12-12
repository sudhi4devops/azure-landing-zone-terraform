variable "name_prefix" {
  description = "Prefix used for every resource name, e.g. lz-dev"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group that holds the Bastion host and its public IP"
  type        = string
}

variable "subnet_id" {
  description = "ID of the hub subnet named AzureBastionSubnet (/26 or larger)"
  type        = string

  validation {
    condition     = endswith(var.subnet_id, "/subnets/AzureBastionSubnet")
    error_message = "Azure Bastion must be deployed into a subnet named exactly AzureBastionSubnet."
  }
}

variable "scale_units" {
  description = "Bastion scale units (2-50, Standard SKU); each unit handles roughly 20 concurrent RDP / 40 SSH sessions"
  type        = number
  default     = 2

  validation {
    condition     = var.scale_units >= 2 && var.scale_units <= 50
    error_message = "scale_units must be between 2 and 50."
  }
}

variable "zones" {
  description = "Availability zones for the public IP (empty list for a regional IP)"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags applied to every resource"
  type        = map(string)
  default     = {}
}

variable "name" {
  description = "NSG name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for the NSG"
  type        = string
}

variable "subnet_ids" {
  description = "Subnets to associate with this NSG"
  type        = map(string)
  default     = {}
}

variable "rules" {
  description = "Security rules. Priority must be unique per direction."
  type = list(object({
    name                       = string
    priority                   = number
    direction                  = string
    access                     = string
    protocol                   = string
    source_address_prefix      = string
    destination_port_range     = string
    destination_address_prefix = optional(string, "*")
    source_port_range          = optional(string, "*")
  }))
  default = []
}

variable "tags" {
  description = "Tags applied to the NSG"
  type        = map(string)
  default     = {}
}

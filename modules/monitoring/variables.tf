variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for monitoring resources"
  type        = string
}

variable "retention_in_days" {
  description = "Log Analytics retention"
  type        = number
  default     = 30
}

variable "alert_email" {
  description = "Email address that receives platform alerts"
  type        = string
}

variable "tags" {
  description = "Tags applied to every resource"
  type        = map(string)
  default     = {}
}

output "hub_vnet_id" {
  description = "Hub VNet ID"
  value       = module.network.hub_vnet_id
}

output "spoke_vnet_ids" {
  description = "Spoke VNet IDs"
  value       = module.network.spoke_vnet_ids
}

output "log_analytics_workspace_id" {
  description = "Central Log Analytics workspace"
  value       = module.monitoring.workspace_id
}

output "bastion_dns_name" {
  description = "Bastion host FQDN (null when enable_bastion is false)"
  value       = var.enable_bastion ? module.bastion[0].dns_name : null
}

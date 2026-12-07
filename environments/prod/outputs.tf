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

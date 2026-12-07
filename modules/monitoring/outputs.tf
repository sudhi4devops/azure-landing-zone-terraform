output "workspace_id" {
  description = "Log Analytics workspace resource ID"
  value       = azurerm_log_analytics_workspace.this.id
}

output "action_group_id" {
  description = "Action group used by platform alerts"
  value       = azurerm_monitor_action_group.platform.id
}

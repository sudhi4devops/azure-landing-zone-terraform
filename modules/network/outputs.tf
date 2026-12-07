output "hub_vnet_id" {
  description = "ID of the hub VNet"
  value       = azurerm_virtual_network.hub.id
}

output "spoke_vnet_ids" {
  description = "Map of spoke name => VNet ID"
  value       = { for k, v in azurerm_virtual_network.spoke : k => v.id }
}

output "subnet_ids" {
  description = "Map of every subnet (hub and spokes) => subnet ID"
  value = merge(
    { for k, v in azurerm_subnet.hub : "hub-${k}" => v.id },
    { for k, v in azurerm_subnet.spoke : k => v.id }
  )
}

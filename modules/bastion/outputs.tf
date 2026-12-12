output "id" {
  description = "Bastion host ID"
  value       = azurerm_bastion_host.this.id
}

output "dns_name" {
  description = "FQDN of the Bastion host"
  value       = azurerm_bastion_host.this.dns_name
}

output "public_ip_address" {
  description = "Public IP address of the Bastion host"
  value       = azurerm_public_ip.bastion.ip_address
}

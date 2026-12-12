environment        = "prod"
location           = "qatarcentral"
alert_email        = "platform-alerts@example.com"
admin_source_cidr  = "203.0.113.0/24"
log_retention_days = 90
enable_bastion     = true

hub_address_space = "10.100.0.0/16"
hub_subnets = {
  AzureFirewallSubnet = "10.100.1.0/26"
  AzureBastionSubnet  = "10.100.2.0/26"
  shared-services     = "10.100.3.0/24"
}

spokes = {
  app = {
    address_space = "10.101.0.0/16"
    subnets = {
      web = "10.101.1.0/24"
      api = "10.101.2.0/24"
    }
  }
  data = {
    address_space = "10.102.0.0/16"
    subnets = {
      db = "10.102.1.0/24"
    }
  }
}

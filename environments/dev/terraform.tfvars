environment        = "dev"
location           = "qatarcentral"
alert_email        = "platform-alerts@example.com"
admin_source_cidr  = "203.0.113.0/24"
log_retention_days = 30
enable_bastion     = false

hub_address_space = "10.0.0.0/16"
hub_subnets = {
  AzureFirewallSubnet = "10.0.1.0/26"
  AzureBastionSubnet  = "10.0.2.0/26"
  shared-services     = "10.0.3.0/24"
}

spokes = {
  app = {
    address_space = "10.1.0.0/16"
    subnets = {
      web = "10.1.1.0/24"
      api = "10.1.2.0/24"
    }
  }
  data = {
    address_space = "10.2.0.0/16"
    subnets = {
      db = "10.2.1.0/24"
    }
  }
}

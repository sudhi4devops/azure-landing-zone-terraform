locals {
  name_prefix = "lz-${var.environment}"
  tags = {
    environment = var.environment
    managed_by  = "terraform"
    project     = "azure-landing-zone"
  }
}

resource "azurerm_resource_group" "network" {
  name     = "rg-${local.name_prefix}-network"
  location = var.location
  tags     = local.tags
}

resource "azurerm_resource_group" "monitoring" {
  name     = "rg-${local.name_prefix}-monitoring"
  location = var.location
  tags     = local.tags
}

module "network" {
  source = "../../modules/network"

  name_prefix         = local.name_prefix
  location            = var.location
  resource_group_name = azurerm_resource_group.network.name
  hub_address_space   = var.hub_address_space
  hub_subnets         = var.hub_subnets
  spokes              = var.spokes
  tags                = local.tags
}

module "web_nsg" {
  source = "../../modules/nsg"

  name                = "${local.name_prefix}-web-nsg"
  location            = var.location
  resource_group_name = azurerm_resource_group.network.name
  subnet_ids          = { web = module.network.subnet_ids["app-web"] }
  tags                = local.tags

  rules = [
    {
      name                   = "allow-https-inbound"
      priority               = 100
      direction              = "Inbound"
      access                 = "Allow"
      protocol               = "Tcp"
      source_address_prefix  = "Internet"
      destination_port_range = "443"
    },
    {
      name                   = "allow-ssh-from-admin"
      priority               = 110
      direction              = "Inbound"
      access                 = "Allow"
      protocol               = "Tcp"
      source_address_prefix  = var.admin_source_cidr
      destination_port_range = "22"
    },
    {
      name                   = "deny-all-inbound"
      priority               = 4096
      direction              = "Inbound"
      access                 = "Deny"
      protocol               = "*"
      source_address_prefix  = "*"
      destination_port_range = "*"
    },
  ]
}

module "data_nsg" {
  source = "../../modules/nsg"

  name                = "${local.name_prefix}-data-nsg"
  location            = var.location
  resource_group_name = azurerm_resource_group.network.name
  subnet_ids          = { data = module.network.subnet_ids["data-db"] }
  tags                = local.tags

  rules = [
    {
      name                   = "allow-sql-from-app"
      priority               = 100
      direction              = "Inbound"
      access                 = "Allow"
      protocol               = "Tcp"
      source_address_prefix  = var.spokes["app"].address_space
      destination_port_range = "1433"
    },
    {
      name                   = "deny-all-inbound"
      priority               = 4096
      direction              = "Inbound"
      access                 = "Deny"
      protocol               = "*"
      source_address_prefix  = "*"
      destination_port_range = "*"
    },
  ]
}

module "monitoring" {
  source = "../../modules/monitoring"

  name_prefix         = local.name_prefix
  location            = var.location
  resource_group_name = azurerm_resource_group.monitoring.name
  retention_in_days   = var.log_retention_days
  alert_email         = var.alert_email
  tags                = local.tags
}

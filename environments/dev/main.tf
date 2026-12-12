locals {
  name_prefix = "lz-${var.environment}"
  tags = {
    environment = var.environment
    managed_by  = "terraform"
    project     = "azure-landing-zone"
  }

  # With Bastion on, SSH to the web subnet is only accepted from AzureBastionSubnet;
  # otherwise it falls back to the admin (office/VPN) CIDR.
  ssh_rule = {
    name                   = var.enable_bastion ? "allow-ssh-from-bastion" : "allow-ssh-from-admin"
    priority               = 110
    direction              = "Inbound"
    access                 = "Allow"
    protocol               = "Tcp"
    source_address_prefix  = var.enable_bastion ? var.hub_subnets["AzureBastionSubnet"] : var.admin_source_cidr
    destination_port_range = "22"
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

module "bastion" {
  source = "../../modules/bastion"
  count  = var.enable_bastion ? 1 : 0

  name_prefix         = local.name_prefix
  location            = var.location
  resource_group_name = azurerm_resource_group.network.name
  subnet_id           = module.network.subnet_ids["hub-AzureBastionSubnet"]
  scale_units         = var.bastion_scale_units
  tags                = local.tags
}

module "web_nsg" {
  source = "../../modules/nsg"

  name                = "${local.name_prefix}-web-nsg"
  location            = var.location
  resource_group_name = azurerm_resource_group.network.name
  subnet_ids          = { web = module.network.subnet_ids["app-web"] }
  tags                = local.tags

  rules = concat([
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
      name                   = "deny-all-inbound"
      priority               = 4096
      direction              = "Inbound"
      access                 = "Deny"
      protocol               = "*"
      source_address_prefix  = "*"
      destination_port_range = "*"
    },
  ], [local.ssh_rule])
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

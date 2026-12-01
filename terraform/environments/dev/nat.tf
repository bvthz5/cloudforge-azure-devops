
# =============================================================================
# CLOUDFORGE | NAT GATEWAY
# Purpose: Secure outbound internet connectivity for the deployment agent
# =============================================================================

resource "azurerm_public_ip" "deployment_nat" {
  name                = "pip-cloudforge-agent-nat"
  resource_group_name = azurerm_resource_group.cloudforge.name
  location            = azurerm_resource_group.cloudforge.location

  allocation_method = "Static"
  sku               = "Standard"

  tags = {
    environment = "Development"
    project     = "CloudForge"
    role        = "Deployment Agent NAT"
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_nat_gateway" "deployment" {
  name                = "nat-cloudforge-deploy"
  resource_group_name = azurerm_resource_group.cloudforge.name
  location            = azurerm_resource_group.cloudforge.location

  sku_name                = "Standard"
  idle_timeout_in_minutes = 10

  tags = {
    environment = "Development"
    project     = "CloudForge"
    role        = "Deployment Agent Outbound"
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_nat_gateway_public_ip_association" "deployment" {
  nat_gateway_id       = azurerm_nat_gateway.deployment.id
  public_ip_address_id = azurerm_public_ip.deployment_nat.id
}

resource "azurerm_subnet_nat_gateway_association" "deployment" {
  subnet_id      = azurerm_subnet.deployment.id
  nat_gateway_id = azurerm_nat_gateway.deployment.id
}

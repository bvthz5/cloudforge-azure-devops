
# =============================================================================
# CLOUDFORGE | DEPLOYMENT AGENT INFRASTRUCTURE
# Purpose: Dedicated private Azure DevOps self-hosted agent
# =============================================================================

resource "azurerm_subnet" "deployment" {
  name                 = "snet-deploy"
  resource_group_name  = azurerm_resource_group.cloudforge.name
  virtual_network_name = azurerm_virtual_network.cloudforge_vnet.name
  address_prefixes     = ["10.0.2.0/24"]

  default_outbound_access_enabled = false
}

resource "azurerm_network_security_group" "deployment" {
  name                = "nsg-cloudforge-deploy"
  location            = azurerm_resource_group.cloudforge.location
  resource_group_name = azurerm_resource_group.cloudforge.name

  tags = {
    environment = "Development"
    project     = "CloudForge"
    role        = "Deployment Agent"
  }
}

resource "azurerm_network_security_rule" "deployment_to_production_ssh" {
  name                        = "Allow-Deploy-Agent-SSH-To-Web"
  priority                    = 105
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = "10.0.2.0/24"
  destination_address_prefix  = "10.0.1.4"
  resource_group_name         = azurerm_resource_group.cloudforge.name
  network_security_group_name = azurerm_network_security_group.web.name
}

resource "azurerm_subnet_network_security_group_association" "deployment" {
  subnet_id                 = azurerm_subnet.deployment.id
  network_security_group_id = azurerm_network_security_group.deployment.id
}

resource "azurerm_network_interface" "deployment" {
  name                = "nic-cloudforge-agent"
  location            = azurerm_resource_group.cloudforge.location
  resource_group_name = azurerm_resource_group.cloudforge.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.deployment.id
    private_ip_address_allocation = "Dynamic"
  }

  tags = {
    environment = "Development"
    project     = "CloudForge"
    role        = "Deployment Agent"
  }
}

resource "azurerm_linux_virtual_machine" "deployment" {
  name                = "vm-cloudforge-agent"
  computer_name       = "vm-cloudforge-agent"
  resource_group_name = azurerm_resource_group.cloudforge.name
  location            = azurerm_resource_group.cloudforge.location

  # Changed from Standard_B2s due to Azure subscription capacity restriction.
  size = "Standard_D2ls_v5"

  admin_username                  = "azureuser"
  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.deployment.id
  ]

  admin_ssh_key {
    username   = "azureuser"
    public_key = trimspace(file(pathexpand("~/.ssh/cloudforge_agent_key.pub")))
  }

  source_image_reference {
    publisher = "canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
    disk_size_gb         = 30
  }

  identity {
    type = "SystemAssigned"
  }

  boot_diagnostics {}

  patch_mode            = "ImageDefault"
  patch_assessment_mode = "ImageDefault"
  provision_vm_agent    = true

  tags = {
    environment = "Development"
    project     = "CloudForge"
    role        = "Azure DevOps Deployment Agent"
  }

  lifecycle {
    prevent_destroy = true
  }
}


# =============================================================================
# CLOUDFORGE | AZURE INFRASTRUCTURE
# Environment : Development
# Region      : Central India
# IaC         : Terraform
# =============================================================================

# -----------------------------------------------------------------------------
# 01. RESOURCE GROUP
# -----------------------------------------------------------------------------

resource "azurerm_resource_group" "cloudforge" {
  name     = var.resource_group_name
  location = var.location

  tags = {
    environment = "Development"
    owner       = "DevOps"
    project     = "CloudForge"
  }
}

# -----------------------------------------------------------------------------
# 02. VIRTUAL NETWORK
# -----------------------------------------------------------------------------

resource "azurerm_virtual_network" "cloudforge_vnet" {
  name                = "vnet-cloudforge-dev"
  location            = azurerm_resource_group.cloudforge.location
  resource_group_name = azurerm_resource_group.cloudforge.name

  address_space = ["10.0.0.0/16"]
}

# -----------------------------------------------------------------------------
# 03. DEFAULT SUBNET
# -----------------------------------------------------------------------------

resource "azurerm_subnet" "default" {
  name                 = "default"
  resource_group_name  = azurerm_resource_group.cloudforge.name
  virtual_network_name = azurerm_virtual_network.cloudforge_vnet.name

  address_prefixes = ["10.0.0.0/24"]

  default_outbound_access_enabled = false
}

# -----------------------------------------------------------------------------
# 04. WEB SUBNET
# -----------------------------------------------------------------------------

resource "azurerm_subnet" "web" {
  name                 = "snet-web"
  resource_group_name  = azurerm_resource_group.cloudforge.name
  virtual_network_name = azurerm_virtual_network.cloudforge_vnet.name

  address_prefixes = ["10.0.1.0/24"]

  default_outbound_access_enabled = false
}

# -----------------------------------------------------------------------------
# 05. NETWORK SECURITY GROUP
# -----------------------------------------------------------------------------

resource "azurerm_network_security_group" "web" {
  name                = "nsg-cloudforge-web"
  location            = azurerm_resource_group.cloudforge.location
  resource_group_name = azurerm_resource_group.cloudforge.name
}

# -----------------------------------------------------------------------------
# 06. SECURITY RULE | SSH
# -----------------------------------------------------------------------------

resource "azurerm_network_security_rule" "allow_ssh" {
  name                        = "Allow-SSH-MyIP"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = "103.214.235.24/32"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.cloudforge.name
  network_security_group_name = azurerm_network_security_group.web.name
}

# -----------------------------------------------------------------------------
# 07. SECURITY RULE | HTTP
# -----------------------------------------------------------------------------

resource "azurerm_network_security_rule" "allow_http" {
  name                        = "Allow-HTTP"
  priority                    = 110
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "80"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.cloudforge.name
  network_security_group_name = azurerm_network_security_group.web.name
}

# -----------------------------------------------------------------------------
# 08. SECURITY RULE | HTTPS
# -----------------------------------------------------------------------------

resource "azurerm_network_security_rule" "allow_https" {
  name                        = "Allow-HTTPS"
  priority                    = 120
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.cloudforge.name
  network_security_group_name = azurerm_network_security_group.web.name
}

# -----------------------------------------------------------------------------
# 09. SUBNET-NSG ASSOCIATION
# -----------------------------------------------------------------------------

resource "azurerm_subnet_network_security_group_association" "web" {
  subnet_id                 = azurerm_subnet.web.id
  network_security_group_id = azurerm_network_security_group.web.id
}

# -----------------------------------------------------------------------------
# 10. PUBLIC IP
# -----------------------------------------------------------------------------

resource "azurerm_public_ip" "cloudforge" {
  name                = "pip-cloudforge-dev"
  location            = azurerm_resource_group.cloudforge.location
  resource_group_name = azurerm_resource_group.cloudforge.name

  allocation_method = "Static"
  sku               = "Standard"
  sku_tier          = "Regional"
  ip_version        = "IPv4"

  idle_timeout_in_minutes = 4
}

# -----------------------------------------------------------------------------
# 11. NETWORK INTERFACE
# -----------------------------------------------------------------------------

resource "azurerm_network_interface" "cloudforge" {
  name                = "vm-cloudforge-dev464"
  location            = azurerm_resource_group.cloudforge.location
  resource_group_name = azurerm_resource_group.cloudforge.name

  accelerated_networking_enabled = false
  ip_forwarding_enabled          = false

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.web.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.cloudforge.id
    primary                       = true
  }
}

# -----------------------------------------------------------------------------
# 12. LINUX VIRTUAL MACHINE
# Existing VM imported into Terraform state.
# -----------------------------------------------------------------------------

resource "azurerm_linux_virtual_machine" "cloudforge" {
  name                = "vm-cloudforge-dev"
  computer_name       = "vm-cloudforge-dev"
  resource_group_name = azurerm_resource_group.cloudforge.name
  location            = azurerm_resource_group.cloudforge.location

  size = "Standard_D2ls_v5"

  admin_username                  = "azureuser"
  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.cloudforge.id
  ]

  admin_ssh_key {
    username   = "azureuser"
    public_key = trimspace(file(pathexpand("~/.ssh/cloudforge_vm.pub")))
  }

  source_image_reference {
    publisher = "canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  os_disk {
    name                 = "vm-cloudforge-dev_OsDisk_1_e09d7ddf99594a608f6f0ce36b75f714"
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_ZRS"
    disk_size_gb         = 30
  }

  identity {
    type = "SystemAssigned"
  }

  additional_capabilities {
    hibernation_enabled = false
    ultra_ssd_enabled   = false
  }

  boot_diagnostics {}

  encryption_at_host_enabled = false
  secure_boot_enabled        = false
  vtpm_enabled               = false

  patch_mode            = "ImageDefault"
  patch_assessment_mode = "ImageDefault"
  provision_vm_agent    = true
}

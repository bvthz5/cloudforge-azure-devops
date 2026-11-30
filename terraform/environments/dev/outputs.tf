# =============================================================================
# CLOUDFORGE | TERRAFORM OUTPUTS
# Environment : Development
# Purpose     : Display important Azure infrastructure details
# =============================================================================

output "resource_group_name" {
  description = "Name of the CloudForge resource group"
  value       = azurerm_resource_group.cloudforge.name
}

output "virtual_network_name" {
  description = "Name of the CloudForge virtual network"
  value       = azurerm_virtual_network.cloudforge_vnet.name
}

output "web_subnet_name" {
  description = "Name of the web subnet"
  value       = azurerm_subnet.web.name
}

output "virtual_machine_name" {
  description = "Name of the CloudForge Linux virtual machine"
  value       = azurerm_linux_virtual_machine.cloudforge.name
}

output "vm_private_ip" {
  description = "Private IP address of the CloudForge VM"
  value       = azurerm_network_interface.cloudforge.ip_configuration[0].private_ip_address
}

output "vm_public_ip" {
  description = "Public IP address of the CloudForge VM"
  value       = azurerm_public_ip.cloudforge.ip_address
}

output "acr_name" {
  description = "Azure Container Registry name"
  value       = azurerm_container_registry.cloudforge.name
}

output "acr_login_server" {
  description = "Azure Container Registry login server"
  value       = azurerm_container_registry.cloudforge.login_server
}

output "vm_ssh_command" {
  description = "SSH command to connect to the CloudForge VM"
  value       = "ssh -i ~/.ssh/vm-cloudforge-dev_key.pem azureuser@${azurerm_public_ip.cloudforge.ip_address}"
}


# =============================================================================
# CLOUDFORGE | AZURE CONTAINER REGISTRY
# Environment : Development
# Purpose     : Container image storage and VM image-pull permissions
# =============================================================================

# -----------------------------------------------------------------------------
# 01. AZURE CONTAINER REGISTRY
# -----------------------------------------------------------------------------

resource "azurerm_container_registry" "cloudforge" {
  name                = "acrcforge1796040489"
  resource_group_name = var.resource_group_name
  location            = var.location

  sku = "Basic"

  admin_enabled                 = false
  anonymous_pull_enabled        = false
  public_network_access_enabled = true

  network_rule_bypass_option = "AzureServices"

  data_endpoint_enabled   = false
  zone_redundancy_enabled = false
  export_policy_enabled   = true

  # Protect the existing registry from accidental destruction.
  lifecycle {
    prevent_destroy = true
  }
}

# -----------------------------------------------------------------------------
# 02. VM MANAGED IDENTITY | ACR PULL PERMISSION
# -----------------------------------------------------------------------------

resource "azurerm_role_assignment" "acr_pull" {
  name = "6bb73ed9-24ed-4b7c-aa90-28099907e16e"

  scope                = azurerm_container_registry.cloudforge.id
  role_definition_name = "AcrPull"

  principal_id = azurerm_linux_virtual_machine.cloudforge.identity[0].principal_id

  # Protect the existing permission from accidental destruction.
  lifecycle {
    prevent_destroy = true
  }
}

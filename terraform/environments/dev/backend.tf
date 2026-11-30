
# =============================================================================
# CLOUDFORGE | TERRAFORM REMOTE BACKEND
# Cloud Provider : Microsoft Azure
# Backend       : Azure Blob Storage
# Environment   : Development
# =============================================================================

terraform {
  backend "azurerm" {
    resource_group_name  = "rg-cloudforge-dev"
    storage_account_name = "cloudforgetfstate179604"
    container_name       = "tfstate"
    key                  = "cloudforge-dev.tfstate"

    # Authenticate through Microsoft Entra ID and Azure CLI.
    use_azuread_auth = true
    use_cli          = true
  }
}

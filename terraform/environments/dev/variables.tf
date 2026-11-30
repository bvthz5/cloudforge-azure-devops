variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "location" {
  description = "Azure deployment region"
  type        = string
  default     = "centralindia"
}

variable "resource_group_name" {
  description = "Existing CloudForge resource group"
  type        = string
  default     = "rg-cloudforge-dev"
}
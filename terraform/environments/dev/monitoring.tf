
# =============================================================================
# CLOUDFORGE | AZURE MONITORING
# Environment : Development
# VM          : vm-cloudforge-dev
# Agent       : Azure Monitor Agent (AMA)
# Logs        : Log Analytics Workspace
# =============================================================================

# -----------------------------------------------------------------------------
# 1. LOG ANALYTICS WORKSPACE
# -----------------------------------------------------------------------------

resource "azurerm_log_analytics_workspace" "cloudforge" {
  name                = "law-cloudforge-dev"
  location            = azurerm_resource_group.cloudforge.location
  resource_group_name = azurerm_resource_group.cloudforge.name

  sku               = "PerGB2018"
  retention_in_days = 30
  daily_quota_gb    = 1

  tags = {
    project     = "CloudForge"
    environment = "dev"
    managed_by  = "terraform"
    component   = "monitoring"
  }
}

# -----------------------------------------------------------------------------
# 2. LINUX DATA COLLECTION RULE
# -----------------------------------------------------------------------------

resource "azurerm_monitor_data_collection_rule" "cloudforge_linux" {
  name                = "dcr-cloudforge-linux"
  resource_group_name = azurerm_resource_group.cloudforge.name
  location            = azurerm_resource_group.cloudforge.location

  description = "Collect Linux CPU, memory, disk performance counters and selected Syslog events from CloudForge production VM."

  destinations {
    log_analytics {
      name                  = "cloudforge-log-analytics"
      workspace_resource_id = azurerm_log_analytics_workspace.cloudforge.id
    }
  }

  data_sources {
    performance_counter {
      name = "cloudforge-linux-performance"

      streams = [
        "Microsoft-Perf"
      ]

      sampling_frequency_in_seconds = 60

      counter_specifiers = [
        "\\Processor(*)\\% Processor Time",

        "\\Memory(*)\\Available MBytes Memory",
        "\\Memory(*)\\% Used Memory",

        "\\Logical Disk(*)\\% Used Space",
        "\\Logical Disk(*)\\Free Megabytes"
      ]
    }

    syslog {
      name = "cloudforge-linux-syslog"

      streams = [
        "Microsoft-Syslog"
      ]

      facility_names = [
        "auth",
        "authpriv",
        "daemon",
        "kern",
        "syslog",
        "user"
      ]

      log_levels = [
        "Warning",
        "Error",
        "Critical",
        "Alert",
        "Emergency"
      ]
    }
  }

  data_flow {
    streams = [
      "Microsoft-Perf",
      "Microsoft-Syslog"
    ]

    destinations = [
      "cloudforge-log-analytics"
    ]
  }

  tags = {
    project     = "CloudForge"
    environment = "dev"
    managed_by  = "terraform"
    component   = "monitoring"
  }
}

# -----------------------------------------------------------------------------
# 3. AZURE MONITOR AGENT EXTENSION
# -----------------------------------------------------------------------------

resource "azurerm_virtual_machine_extension" "ama" {
  name                       = "AzureMonitorLinuxAgent"
  virtual_machine_id         = azurerm_linux_virtual_machine.cloudforge.id
  publisher                  = "Microsoft.Azure.Monitor"
  type                       = "AzureMonitorLinuxAgent"
  type_handler_version       = "1.0"
  auto_upgrade_minor_version = true
  automatic_upgrade_enabled  = true

  tags = {
    project     = "CloudForge"
    environment = "dev"
    managed_by  = "terraform"
    component   = "monitoring"
  }
}

# -----------------------------------------------------------------------------
# 4. DATA COLLECTION RULE ASSOCIATION
# -----------------------------------------------------------------------------

resource "azurerm_monitor_data_collection_rule_association" "cloudforge_vm" {
  name                    = "assoc-cloudforge-dev-vm"
  target_resource_id      = azurerm_linux_virtual_machine.cloudforge.id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.cloudforge_linux.id

  depends_on = [
    azurerm_virtual_machine_extension.ama
  ]
}

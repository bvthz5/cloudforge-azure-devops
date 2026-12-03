
# ============================================================
# CloudForge - Azure Monitor Alert Rules
# Environment: Development
# ============================================================

# ------------------------------------------------------------
# 1. CPU Alert
# Azure VM metric: Percentage CPU
# Trigger: Average CPU > 80% over 5 minutes
# ------------------------------------------------------------

resource "azurerm_monitor_metric_alert" "cloudforge_cpu_high" {
  name                = "alert-cloudforge-cpu-high"
  resource_group_name = azurerm_resource_group.cloudforge.name
  scopes              = [azurerm_linux_virtual_machine.cloudforge.id]

  description   = "CloudForge development VM CPU usage exceeded 80%."
  severity      = 2
  enabled       = true
  auto_mitigate = true

  frequency   = "PT1M"
  window_size = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  tags = {
    project     = "CloudForge"
    environment = "dev"
    managed_by  = "terraform"
  }
}

# ------------------------------------------------------------
# 2. Memory Alert
# Log Analytics Perf table
# Trigger: Average memory usage > 85%
# ------------------------------------------------------------

resource "azurerm_monitor_scheduled_query_rules_alert_v2" "cloudforge_memory_high" {
  name                = "alert-cloudforge-memory-high"
  resource_group_name = azurerm_resource_group.cloudforge.name
  location            = azurerm_resource_group.cloudforge.location

  display_name         = "CloudForge - High Memory Usage"
  description          = "Average VM memory usage exceeded 85%."
  severity             = 2
  enabled              = true
  evaluation_frequency = "PT5M"
  window_duration      = "PT5M"

  scopes = [
    azurerm_log_analytics_workspace.cloudforge.id
  ]

  criteria {
    query = <<-KQL
      Perf
      | where TimeGenerated > ago(5m)
      | where ObjectName == "Memory"
      | where CounterName == "% Used Memory"
      | summarize AverageMemory = avg(CounterValue) by Computer
    KQL

    time_aggregation_method = "Average"
    metric_measure_column   = "AverageMemory"
    operator                = "GreaterThan"
    threshold               = 85

    failing_periods {
      minimum_failing_periods_to_trigger_alert = 1
      number_of_evaluation_periods             = 1
    }
  }

  auto_mitigation_enabled          = true
  workspace_alerts_storage_enabled = false
  query_time_range_override        = "PT5M"

  tags = {
    project     = "CloudForge"
    environment = "dev"
    managed_by  = "terraform"
  }
}

# ------------------------------------------------------------
# 3. Disk Alert
# Log Analytics Perf table
# Monitor total filesystem only (avoids Docker overlay duplicates)
# Trigger: Average disk usage > 85%
# ------------------------------------------------------------

resource "azurerm_monitor_scheduled_query_rules_alert_v2" "cloudforge_disk_high" {
  name                = "alert-cloudforge-disk-high"
  resource_group_name = azurerm_resource_group.cloudforge.name
  location            = azurerm_resource_group.cloudforge.location

  display_name         = "CloudForge - High Disk Usage"
  description          = "Total filesystem disk usage exceeded 85%."
  severity             = 2
  enabled              = true
  evaluation_frequency = "PT5M"
  window_duration      = "PT5M"

  scopes = [
    azurerm_log_analytics_workspace.cloudforge.id
  ]

  criteria {
    query = <<-KQL
      Perf
      | where TimeGenerated > ago(5m)
      | where ObjectName == "Logical Disk"
      | where CounterName == "% Used Space"
      | where InstanceName == "total"
      | summarize AverageDisk = avg(CounterValue) by Computer
    KQL

    time_aggregation_method = "Average"
    metric_measure_column   = "AverageDisk"
    operator                = "GreaterThan"
    threshold               = 85

    failing_periods {
      minimum_failing_periods_to_trigger_alert = 1
      number_of_evaluation_periods             = 1
    }
  }

  auto_mitigation_enabled          = true
  workspace_alerts_storage_enabled = false
  query_time_range_override        = "PT5M"

  tags = {
    project     = "CloudForge"
    environment = "dev"
    managed_by  = "terraform"
  }
}

# ------------------------------------------------------------
# 4. VM Heartbeat Alert
# Log Analytics Heartbeat table
# Trigger: No heartbeat for 10 minutes
# ------------------------------------------------------------

resource "azurerm_monitor_scheduled_query_rules_alert_v2" "cloudforge_heartbeat_missing" {
  name                = "alert-cloudforge-heartbeat-missing"
  resource_group_name = azurerm_resource_group.cloudforge.name
  location            = azurerm_resource_group.cloudforge.location

  display_name         = "CloudForge - VM Heartbeat Missing"
  description          = "No heartbeat received from vm-cloudforge-dev for 10 minutes."
  severity             = 1
  enabled              = true
  evaluation_frequency = "PT5M"
  window_duration      = "PT10M"

  scopes = [
    azurerm_log_analytics_workspace.cloudforge.id
  ]

  criteria {
    query = <<-KQL
      let expected = datatable(Computer:string)["vm-cloudforge-dev"];
      let recent = Heartbeat
        | where TimeGenerated > ago(10m)
        | summarize Heartbeats = count() by Computer;
      expected
        | join kind=leftouter recent on Computer
        | extend Heartbeats = coalesce(Heartbeats, 0)
        | where Heartbeats == 0
        | project MissingHeartbeat = 1
    KQL

    time_aggregation_method = "Maximum"
    metric_measure_column   = "MissingHeartbeat"
    operator                = "GreaterThan"
    threshold               = 0

    failing_periods {
      minimum_failing_periods_to_trigger_alert = 1
      number_of_evaluation_periods             = 1
    }
  }

  auto_mitigation_enabled          = true
  workspace_alerts_storage_enabled = false
  query_time_range_override        = "PT10M"

  tags = {
    project     = "CloudForge"
    environment = "dev"
    managed_by  = "terraform"
  }
}

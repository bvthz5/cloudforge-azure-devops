
# ============================================================
# CloudForge - Private Monitoring Network Rules
# Allows only the deployment/monitoring subnet to scrape
# Node Exporter and cAdvisor on the production VM.
# ============================================================

resource "azurerm_network_security_rule" "allow_node_exporter" {
  name      = "Allow-Monitoring-Node-Exporter"
  priority  = 130
  direction = "Inbound"
  access    = "Allow"
  protocol  = "Tcp"

  source_port_range          = "*"
  destination_port_range     = "9100"
  source_address_prefix      = "10.0.2.0/24"
  destination_address_prefix = "10.0.1.4"

  resource_group_name         = azurerm_resource_group.cloudforge.name
  network_security_group_name = azurerm_network_security_group.web.name
}

resource "azurerm_network_security_rule" "allow_cadvisor" {
  name      = "Allow-Monitoring-cAdvisor"
  priority  = 140
  direction = "Inbound"
  access    = "Allow"
  protocol  = "Tcp"

  source_port_range          = "*"
  destination_port_range     = "8080"
  source_address_prefix      = "10.0.2.0/24"
  destination_address_prefix = "10.0.1.4"

  resource_group_name         = azurerm_resource_group.cloudforge.name
  network_security_group_name = azurerm_network_security_group.web.name
}

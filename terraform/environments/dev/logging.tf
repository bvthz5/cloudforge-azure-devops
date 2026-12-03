# ============================================================
# CloudForge - Centralized Logging Network
# Purpose: Allow production VM to send logs to private Loki
# ============================================================

resource "azurerm_network_security_rule" "allow_loki" {
  name      = "Allow-Loki-From-Production"
  priority  = 150
  direction = "Inbound"
  access    = "Allow"
  protocol  = "Tcp"

  source_port_range          = "*"
  destination_port_range     = "3100"
  source_address_prefix      = "10.0.1.0/24"
  destination_address_prefix = "10.0.2.4"

  resource_group_name         = azurerm_resource_group.cloudforge.name
  network_security_group_name = azurerm_network_security_group.deployment.name
}

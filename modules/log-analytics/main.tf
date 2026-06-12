# Implements this reusable Azure landing-zone module with secure enterprise defaults.
resource "azurerm_log_analytics_workspace" "this" {
  # Log Analytics is the central sink for diagnostics, app telemetry, and alert queries.
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = var.sku
  retention_in_days   = var.retention_in_days
  tags                = var.tags
}

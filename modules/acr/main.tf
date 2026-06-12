# Implements this reusable Azure landing-zone module with secure enterprise defaults.
resource "azurerm_container_registry" "this" {
  # Premium is required for private endpoints and enterprise registry controls.
  name                          = var.name
  resource_group_name           = var.resource_group_name
  location                      = var.location
  sku                           = var.sku
  admin_enabled                 = false
  public_network_access_enabled = false
  quarantine_policy_enabled     = var.quarantine_policy_enabled
  trust_policy_enabled          = var.content_trust_enabled
  tags                          = var.tags

  lifecycle {
    prevent_destroy = true
  }
}

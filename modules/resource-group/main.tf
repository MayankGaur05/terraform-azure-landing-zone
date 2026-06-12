# Implements this reusable Azure landing-zone module with secure enterprise defaults.
resource "azurerm_resource_group" "this" {
  name     = var.name
  location = var.location
  tags     = var.tags
}

# Implements this reusable Azure landing-zone module with secure enterprise defaults.
resource "azurerm_user_assigned_identity" "this" {
  # User-assigned identity gives workloads a stable principal that can outlive individual compute resources.
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

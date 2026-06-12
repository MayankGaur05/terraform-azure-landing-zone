# Implements this reusable Azure landing-zone module with secure enterprise defaults.
resource "azurerm_application_insights" "this" {
  # Workspace-based mode centralizes logs and metrics in Log Analytics.
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  application_type    = var.application_type
  workspace_id        = var.workspace_id
  tags                = var.tags
}

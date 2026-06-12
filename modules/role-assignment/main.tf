# Implements this reusable Azure landing-zone module with secure enterprise defaults.
resource "azurerm_role_assignment" "this" {
  # Keep RBAC assignment generic so least-privilege grants can be composed by environment roots.
  scope                = var.scope
  role_definition_name = var.role_definition_name
  principal_id         = var.principal_id
}

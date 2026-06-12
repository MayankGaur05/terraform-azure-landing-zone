# Publishes key resource attributes for composition by environment roots and other modules.
output "id" { value = azurerm_log_analytics_workspace.this.id }
output "workspace_id" { value = azurerm_log_analytics_workspace.this.workspace_id }
output "name" { value = azurerm_log_analytics_workspace.this.name }

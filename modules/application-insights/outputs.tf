# Publishes key resource attributes for composition by environment roots and other modules.
output "id" { value = azurerm_application_insights.this.id }
output "connection_string" {
  value     = azurerm_application_insights.this.connection_string
  sensitive = true
}
output "instrumentation_key" {
  value     = azurerm_application_insights.this.instrumentation_key
  sensitive = true
}

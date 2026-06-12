# Publishes key resource attributes for composition by environment roots and other modules.
output "action_group_id" { value = azurerm_monitor_action_group.this.id }
output "metric_alert_ids" { value = { for k, v in azurerm_monitor_metric_alert.this : k => v.id } }
output "scheduled_query_alert_ids" { value = { for k, v in azurerm_monitor_scheduled_query_rules_alert_v2.this : k => v.id } }

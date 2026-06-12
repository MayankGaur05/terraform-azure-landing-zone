# Implements this reusable Azure landing-zone module with secure enterprise defaults.
resource "azurerm_monitor_diagnostic_setting" "this" {
  name                       = var.name
  target_resource_id         = var.target_resource_id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  dynamic "enabled_log" {
    # Log categories differ by resource type, so callers pass the exact categories to enable.
    for_each = var.enabled_logs
    content {
      category = enabled_log.value
    }
  }

  dynamic "metric" {
    # Metrics default to AllMetrics when the target resource supports it.
    for_each = var.enabled_metrics
    content {
      category = metric.value
      enabled  = true
    }
  }
}

# Implements this reusable Azure landing-zone module with secure enterprise defaults.
resource "azurerm_monitor_action_group" "this" {
  # Action groups centralize notification targets so alerts can share the same responders.
  name                = var.action_group_name
  resource_group_name = var.resource_group_name
  short_name          = var.action_group_short_name
  tags                = var.tags

  dynamic "email_receiver" {
    # Email receivers are map-driven to keep receiver names stable in Terraform state.
    for_each = var.email_receivers
    content {
      name          = email_receiver.key
      email_address = email_receiver.value
    }
  }
}

# Metric alerts are passed in as data so teams can extend monitoring without changing the module.
resource "azurerm_monitor_metric_alert" "this" {
  for_each = var.metric_alerts

  name                = each.key
  resource_group_name = var.resource_group_name
  scopes              = each.value.scopes
  description         = each.value.description
  severity            = each.value.severity
  frequency           = each.value.frequency
  window_size         = each.value.window_size
  enabled             = true
  tags                = var.tags

  criteria {
    # Each alert defines its own namespace and metric because Azure resource types expose different metrics.
    metric_namespace = each.value.metric_namespace
    metric_name      = each.value.metric_name
    aggregation      = each.value.aggregation
    operator         = each.value.operator
    threshold        = each.value.threshold
  }

  action {
    action_group_id = azurerm_monitor_action_group.this.id
  }
}

# Scheduled query alerts cover signals that are best detected from Log Analytics tables.
resource "azurerm_monitor_scheduled_query_rules_alert_v2" "this" {
  for_each = var.scheduled_query_alerts

  name                 = each.key
  resource_group_name  = var.resource_group_name
  location             = var.location
  scopes               = each.value.scopes
  description          = each.value.description
  severity             = each.value.severity
  enabled              = true
  evaluation_frequency = each.value.evaluation_frequency
  window_duration      = each.value.window_duration
  tags                 = var.tags

  criteria {
    query                   = each.value.query
    time_aggregation_method = each.value.time_aggregation_method
    operator                = each.value.operator
    threshold               = each.value.threshold

    failing_periods {
      minimum_failing_periods_to_trigger_alert = each.value.minimum_failing_periods_to_trigger_alert
      number_of_evaluation_periods             = each.value.number_of_evaluation_periods
    }
  }

  action {
    action_groups = [azurerm_monitor_action_group.this.id]
  }
}

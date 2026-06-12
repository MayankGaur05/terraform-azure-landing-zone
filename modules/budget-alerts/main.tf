# Implements this reusable Azure landing-zone module with secure enterprise defaults.
resource "azurerm_consumption_budget_subscription" "this" {
  # Subscription budgets provide environment-level cost guardrails and notification thresholds.
  name            = var.name
  subscription_id = var.subscription_id
  amount          = var.amount
  time_grain      = "Monthly"

  time_period {
    start_date = var.start_date
    end_date   = var.end_date
  }

  dynamic "notification" {
    # Default thresholds are 80, 90, and 100 percent, but callers can tune them per environment.
    for_each = var.thresholds
    content {
      enabled        = true
      threshold      = notification.value
      operator       = "GreaterThan"
      threshold_type = "Actual"
      contact_emails = var.contact_emails
    }
  }
}

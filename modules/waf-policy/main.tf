# Implements this reusable Azure landing-zone module with secure enterprise defaults.
resource "azurerm_cdn_frontdoor_firewall_policy" "this" {
  # Front Door WAF names cannot contain hyphens, so the CAF name is normalized here.
  name                = replace(var.name, "-", "")
  resource_group_name = var.resource_group_name
  sku_name            = var.sku_name
  enabled             = true
  mode                = "Prevention"

  managed_rule {
    # Microsoft_DefaultRuleSet provides baseline OWASP-style protections.
    type    = "Microsoft_DefaultRuleSet"
    version = var.default_rule_set_version
    action  = "Block"
  }

  managed_rule {
    # Bot Manager blocks common automated and malicious bot traffic patterns.
    type    = "Microsoft_BotManagerRuleSet"
    version = var.bot_manager_rule_set_version
    action  = "Block"
  }

  custom_rule {
    # Rate limiting reduces abuse and application-layer denial-of-service pressure.
    name                           = "RateLimit"
    enabled                        = var.rate_limit_enabled
    priority                       = 10
    type                           = "RateLimitRule"
    action                         = "Block"
    rate_limit_duration_in_minutes = var.rate_limit_duration_in_minutes
    rate_limit_threshold           = var.rate_limit_threshold
    match_condition {
      match_variable = "RequestUri"
      operator       = "BeginsWith"
      match_values   = ["/"]
    }
  }

  dynamic "custom_rule" {
    # Geo blocking is optional and only emitted when countries are provided.
    for_each = length(var.geo_block_countries) == 0 ? [] : [1]
    content {
      name     = "GeoBlock"
      enabled  = true
      priority = 20
      type     = "MatchRule"
      action   = "Block"
      match_condition {
        match_variable = "RemoteAddr"
        operator       = "GeoMatch"
        match_values   = var.geo_block_countries
      }
    }
  }

  dynamic "custom_rule" {
    # IP allow lists can be used for controlled administrative or partner access paths.
    for_each = length(var.ip_allow_list) == 0 ? [] : [1]
    content {
      name     = "IpAllowList"
      enabled  = true
      priority = 30
      type     = "MatchRule"
      action   = "Allow"
      match_condition {
        match_variable = "RemoteAddr"
        operator       = "IPMatch"
        match_values   = var.ip_allow_list
      }
    }
  }

  dynamic "custom_rule" {
    # IP deny lists block known-bad sources before traffic reaches the origin.
    for_each = length(var.ip_deny_list) == 0 ? [] : [1]
    content {
      name     = "IpDenyList"
      enabled  = true
      priority = 40
      type     = "MatchRule"
      action   = "Block"
      match_condition {
        match_variable = "RemoteAddr"
        operator       = "IPMatch"
        match_values   = var.ip_deny_list
      }
    }
  }
}

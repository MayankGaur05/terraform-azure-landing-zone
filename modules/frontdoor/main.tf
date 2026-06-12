# Implements this reusable Azure landing-zone module with secure enterprise defaults.
resource "azurerm_cdn_frontdoor_profile" "this" {
  # The SKU is configurable so environments can choose Standard or Premium; Private Link requires Premium.
  name                = var.profile_name
  resource_group_name = var.resource_group_name
  sku_name            = var.sku_name
  tags                = var.tags
}

# One endpoint per application keeps routes and hostnames independently manageable.
resource "azurerm_cdn_frontdoor_endpoint" "this" {
  for_each = var.applications

  name                     = each.value.endpoint_name
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id
  enabled                  = true
  tags                     = var.tags
}

# Origin groups define health probing and load balancing behavior for each application.
resource "azurerm_cdn_frontdoor_origin_group" "this" {
  for_each = var.applications

  name                     = each.value.origin_group_name
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id
  session_affinity_enabled = try(each.value.session_affinity_enabled, false)

  load_balancing {
    sample_size                 = try(each.value.load_balancing.sample_size, 4)
    successful_samples_required = try(each.value.load_balancing.successful_samples_required, 3)
  }

  health_probe {
    interval_in_seconds = try(each.value.health_probe.interval_in_seconds, 100)
    path                = try(each.value.health_probe.path, "/health")
    protocol            = try(each.value.health_probe.protocol, "Https")
    request_type        = try(each.value.health_probe.request_type, "GET")
  }
}

# Origins are flattened from the application map so each app can define one or more backends.
resource "azurerm_cdn_frontdoor_origin" "this" {
  for_each = {
    for origin in flatten([
      for app_key, app in var.applications : [
        for origin_key, origin in app.origins : merge(origin, {
          app_key    = app_key
          origin_key = origin_key
        })
      ]
    ]) : "${origin.app_key}.${origin.origin_key}" => origin
  }

  name                           = each.value.name
  cdn_frontdoor_origin_group_id  = azurerm_cdn_frontdoor_origin_group.this[each.value.app_key].id
  enabled                        = true
  host_name                      = each.value.host_name
  origin_host_header             = try(each.value.origin_host_header, each.value.host_name)
  http_port                      = try(each.value.http_port, 80)
  https_port                     = try(each.value.https_port, 443)
  priority                       = try(each.value.priority, 1)
  weight                         = try(each.value.weight, 1000)
  certificate_name_check_enabled = true

  dynamic "private_link" {
    # Premium Private Link lets Front Door reach private App Service origins without exposing them publicly.
    for_each = try(each.value.private_link, null) == null ? [] : [each.value.private_link]
    content {
      request_message        = try(private_link.value.request_message, "Front Door private origin access")
      location               = private_link.value.location
      private_link_target_id = private_link.value.target_id
      target_type            = try(private_link.value.target_type, "sites")
    }
  }

  lifecycle {
    precondition {
      condition     = var.sku_name == "Premium_AzureFrontDoor" || try(each.value.private_link, null) == null
      error_message = "Front Door Private Link origins require sku_name = Premium_AzureFrontDoor."
    }
  }
}

# Routes connect endpoint paths to their origin group and enforce HTTPS redirection.
resource "azurerm_cdn_frontdoor_route" "this" {
  for_each = var.applications

  name                          = each.value.route_name
  cdn_frontdoor_endpoint_id     = azurerm_cdn_frontdoor_endpoint.this[each.key].id
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.this[each.key].id
  cdn_frontdoor_origin_ids      = [for origin_key, origin in each.value.origins : azurerm_cdn_frontdoor_origin.this["${each.key}.${origin_key}"].id]
  enabled                       = true
  forwarding_protocol           = try(each.value.forwarding_protocol, "HttpsOnly")
  https_redirect_enabled        = true
  patterns_to_match             = try(each.value.patterns_to_match, ["/*"])
  supported_protocols           = ["Http", "Https"]
  link_to_default_domain        = true
}

# A security policy is created per endpoint so WAF works when multiple applications are configured.
resource "azurerm_cdn_frontdoor_security_policy" "this" {
  for_each = var.waf_policy_id == null ? {} : azurerm_cdn_frontdoor_endpoint.this

  name                     = "${each.value.name}-security"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id

  security_policies {
    firewall {
      cdn_frontdoor_firewall_policy_id = var.waf_policy_id

      association {
        patterns_to_match = ["/*"]
        domain {
          cdn_frontdoor_domain_id = each.value.id
        }
      }
    }
  }
}

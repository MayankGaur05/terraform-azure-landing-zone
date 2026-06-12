# Compatibility wrapper for callers that use the hyphenated Front Door module path.
module "frontdoor" {
  source = "../frontdoor"

  profile_name        = var.profile_name
  resource_group_name = var.resource_group_name
  sku_name            = var.sku_name
  waf_policy_id       = var.waf_policy_id
  applications        = var.applications
  tags                = var.tags
}

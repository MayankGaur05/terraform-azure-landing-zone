# Generates CAF-aligned names from workload, environment, region, and instance inputs.
locals {
  # The base segment follows the requested CAF pattern: workload-environment-region-instance.
  base         = "${var.workload}-${var.environment}-${var.region}-${var.instance}"
  compact_base = lower(replace(local.base, "-", ""))

  # Globally unique resources need compact names; a short deterministic hash avoids collisions.
  storage_hash = substr(md5(local.base), 0, 5)
  storage_name = substr("st${local.compact_base}${local.storage_hash}", 0, 24)

  # Keep all generated names in one map so environments consume a single naming contract.
  resource_names = {
    resource_group       = "rg-${local.base}"
    virtual_network      = "vnet-${local.base}"
    network_security_grp = "nsg-${local.base}"
    route_table          = "rt-${local.base}"
    key_vault            = substr("kv-${local.base}", 0, 24)
    storage_account      = local.storage_name
    log_analytics        = "law-${local.base}"
    app_insights         = "appi-${local.base}"
    acr                  = substr("acr${local.compact_base}${local.storage_hash}", 0, 50)
    app_service_plan     = "asp-${local.base}"
    web_app              = "app-${local.base}"
    frontdoor_profile    = "fd-${local.base}"
    frontdoor_endpoint   = "fde-${local.base}"
    waf_policy           = "waf-${local.base}"
    managed_identity     = "id-${local.base}"
  }
}

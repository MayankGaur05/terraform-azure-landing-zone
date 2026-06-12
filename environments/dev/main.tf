# Composes reusable modules into a complete CAF-aligned Azure landing zone for this environment.
locals {
  # Private Link zones keep PaaS services reachable over private IPs inside the landing-zone VNet.
  private_dns_zones = [
    "privatelink.vaultcore.azure.net",
    "privatelink.blob.core.windows.net",
    "privatelink.azurewebsites.net",
    "privatelink.azurecr.io"
  ]
}

# Centralized naming and tags keep CAF governance consistent across all modules.
module "naming" {
  source      = "../../modules/naming"
  workload    = var.workload
  environment = var.environment
  region      = var.region_code
}

module "tags" {
  source              = "../../modules/tags"
  application         = var.workload
  environment         = var.environment
  owner               = var.owner
  cost_center         = var.cost_center
  business_unit       = var.business_unit
  criticality         = var.criticality
  data_classification = var.data_classification
  created_by          = var.created_by
}

# Resource groups separate shared, network, and workload resources for cleaner RBAC and lifecycle control.
module "rg_shared" {
  source   = "../../modules/resource-group"
  name     = "rg-platform-shared"
  location = var.location
  tags     = module.tags.tags
}

module "rg_network" {
  source   = "../../modules/resource-group"
  name     = "rg-network-${var.environment}"
  location = var.location
  tags     = module.tags.tags
}

module "rg_app" {
  source   = "../../modules/resource-group"
  name     = "rg-app-${var.environment}"
  location = var.location
  tags     = module.tags.tags
}

# Baseline network controls are created once and associated to every subnet below.
module "nsg" {
  source              = "../../modules/network-security-group"
  name                = module.naming.names.network_security_grp
  location            = var.location
  resource_group_name = module.rg_network.name
  tags                = module.tags.tags
}

module "route_table" {
  source              = "../../modules/route-table"
  name                = module.naming.names.route_table
  location            = var.location
  resource_group_name = module.rg_network.name
  tags                = module.tags.tags
}

# The VNet uses dedicated subnets for App Service integration, Private Endpoints, and management access.
module "vnet" {
  source              = "../../modules/virtual-network"
  name                = module.naming.names.virtual_network
  location            = var.location
  resource_group_name = module.rg_network.name
  address_space       = ["10.10.0.0/16"]
  tags                = module.tags.tags
  subnets = {
    appsvc-subnet = {
      address_prefixes          = ["10.10.1.0/24"]
      network_security_group_id = module.nsg.id
      route_table_id            = module.route_table.id
      delegation = {
        # App Service regional VNet integration requires delegation to Microsoft.Web/serverFarms.
        name                    = "appsvc-delegation"
        service_delegation_name = "Microsoft.Web/serverFarms"
        actions                 = ["Microsoft.Network/virtualNetworks/subnets/action"]
      }
    }
    private-endpoint-subnet = {
      address_prefixes          = ["10.10.2.0/24"]
      network_security_group_id = module.nsg.id
      route_table_id            = module.route_table.id
      # Private endpoint network policies are disabled to allow Azure Private Link NIC placement.
      private_endpoint_network_policies = "Disabled"
    }
    management-subnet = {
      address_prefixes          = ["10.10.3.0/24"]
      network_security_group_id = module.nsg.id
      route_table_id            = module.route_table.id
    }
  }
}

# Private DNS links make Key Vault, Storage, App Service, and ACR private endpoints resolvable from the VNet.
module "private_dns" {
  source              = "../../modules/private-dns"
  resource_group_name = module.rg_network.name
  virtual_network_id  = module.vnet.id
  zone_names          = local.private_dns_zones
  tags                = module.tags.tags
}

# Centralized observability services are shared across the environment.
module "law" {
  source              = "../../modules/log-analytics"
  name                = module.naming.names.log_analytics
  location            = var.location
  resource_group_name = module.rg_shared.name
  retention_in_days   = 90
  tags                = module.tags.tags
}

module "appi" {
  source              = "../../modules/application-insights"
  name                = module.naming.names.app_insights
  location            = var.location
  resource_group_name = module.rg_app.name
  workspace_id        = module.law.id
  tags                = module.tags.tags
}

# Key Vault and Storage are deployed with public access disabled and exposed only through private endpoints.
module "kv" {
  source              = "../../modules/keyvault"
  name                = module.naming.names.key_vault
  location            = var.location
  resource_group_name = module.rg_app.name
  tags                = module.tags.tags
}

module "kv_pe" {
  source                         = "../../modules/private-endpoint"
  name                           = "pe-${module.kv.name}"
  location                       = var.location
  resource_group_name            = module.rg_network.name
  subnet_id                      = module.vnet.subnet_ids["private-endpoint-subnet"]
  private_connection_resource_id = module.kv.id
  subresource_names              = ["vault"]
  private_dns_zone_ids           = [module.private_dns.zone_ids["privatelink.vaultcore.azure.net"]]
  tags                           = module.tags.tags
}

module "storage" {
  source              = "../../modules/storage-account"
  name                = module.naming.names.storage_account
  location            = var.location
  resource_group_name = module.rg_app.name
  tags                = module.tags.tags
}

module "storage_pe" {
  source                         = "../../modules/private-endpoint"
  name                           = "pe-${module.storage.name}-blob"
  location                       = var.location
  resource_group_name            = module.rg_network.name
  subnet_id                      = module.vnet.subnet_ids["private-endpoint-subnet"]
  private_connection_resource_id = module.storage.id
  subresource_names              = ["blob"]
  private_dns_zone_ids           = [module.private_dns.zone_ids["privatelink.blob.core.windows.net"]]
  tags                           = module.tags.tags
}

module "diag_storage" {
  source                     = "../../modules/diagnostics"
  target_resource_id         = "${module.storage.id}/blobServices/default"
  log_analytics_workspace_id = module.law.id
  enabled_logs               = ["StorageRead", "StorageWrite", "StorageDelete"]
}

# ACR is shared infrastructure; App Service receives AcrPull through managed identity instead of admin credentials.
module "acr" {
  source              = "../../modules/acr"
  name                = module.naming.names.acr
  location            = var.location
  resource_group_name = module.rg_shared.name
  tags                = module.tags.tags
}

module "acr_pe" {
  source                         = "../../modules/private-endpoint"
  name                           = "pe-${module.acr.name}"
  location                       = var.location
  resource_group_name            = module.rg_network.name
  subnet_id                      = module.vnet.subnet_ids["private-endpoint-subnet"]
  private_connection_resource_id = module.acr.id
  subresource_names              = ["registry"]
  private_dns_zone_ids           = [module.private_dns.zone_ids["privatelink.azurecr.io"]]
  tags                           = module.tags.tags
}

# The web app runs container images from ACR, integrates with the VNet, and stays private behind Front Door.
module "app" {
  source                          = "../../modules/app-service-linux"
  name                            = module.naming.names.web_app
  service_plan_name               = module.naming.names.app_service_plan
  location                        = var.location
  resource_group_name             = module.rg_app.name
  virtual_network_subnet_id       = module.vnet.subnet_ids["appsvc-subnet"]
  container_registry_login_server = module.acr.login_server
  container_image                 = var.container_image
  app_settings = {
    APPLICATIONINSIGHTS_CONNECTION_STRING = module.appi.connection_string
  }
  tags = module.tags.tags
}

# Least-privilege RBAC grants the app identity only the AcrPull role on the registry.
module "acr_pull" {
  source               = "../../modules/role-assignment"
  scope                = module.acr.id
  role_definition_name = "AcrPull"
  principal_id         = module.app.principal_id
}

# WAF is attached to Front Door to enforce managed rules and configurable custom protections.
module "waf" {
  source              = "../../modules/waf-policy"
  name                = module.naming.names.waf_policy
  resource_group_name = module.rg_shared.name
  sku_name            = var.frontdoor_sku_name
}

# Front Door Premium reaches the private App Service origin through Private Link.
module "frontdoor" {
  source              = "../../modules/frontdoor"
  profile_name        = module.naming.names.frontdoor_profile
  resource_group_name = module.rg_shared.name
  sku_name            = var.frontdoor_sku_name
  waf_policy_id       = module.waf.id
  tags                = module.tags.tags
  applications = {
    app = {
      endpoint_name     = module.naming.names.frontdoor_endpoint
      origin_group_name = "og-${var.workload}-${var.environment}-${var.region_code}-001"
      route_name        = "route-${var.workload}-${var.environment}-${var.region_code}-001"
      origins = {
        app = {
          name      = "origin-${module.app.name}"
          host_name = module.app.default_hostname
          private_link = {
            # The origin remains private; Front Door requests Private Link approval to reach the app.
            target_id = module.app.id
            location  = var.location
          }
        }
      }
    }
  }
}

# Diagnostic settings stream platform logs and metrics into the central Log Analytics workspace.
module "diag_app" {
  source                     = "../../modules/diagnostics"
  target_resource_id         = module.app.id
  log_analytics_workspace_id = module.law.id
  enabled_logs               = ["AppServiceHTTPLogs", "AppServiceConsoleLogs", "AppServiceAppLogs"]
}

module "diag_frontdoor" {
  source                     = "../../modules/diagnostics"
  target_resource_id         = module.frontdoor.profile_id
  log_analytics_workspace_id = module.law.id
  enabled_logs               = ["FrontDoorAccessLog", "FrontDoorHealthProbeLog", "FrontDoorWebApplicationFirewallLog"]
}

module "diag_kv" {
  source                     = "../../modules/diagnostics"
  target_resource_id         = module.kv.id
  log_analytics_workspace_id = module.law.id
  enabled_logs               = ["AuditEvent"]
}

module "diag_acr" {
  source                     = "../../modules/diagnostics"
  target_resource_id         = module.acr.id
  log_analytics_workspace_id = module.law.id
  enabled_logs               = ["ContainerRegistryRepositoryEvents", "ContainerRegistryLoginEvents"]
}

# Metric alerts cover common operational signals for the App Service and plan.
module "alerts" {
  source              = "../../modules/monitor-alerts"
  resource_group_name = module.rg_shared.name
  location            = var.location
  action_group_name   = "ag-${var.workload}-${var.environment}-${var.region_code}-001"
  email_receivers     = var.alert_email_receivers
  tags                = module.tags.tags
  metric_alerts = {
    cpu-high = {
      scopes           = [module.app.service_plan_id]
      description      = "CPU greater than 80 percent."
      severity         = 2
      frequency        = "PT5M"
      window_size      = "PT15M"
      metric_namespace = "Microsoft.Web/serverfarms"
      metric_name      = "CpuPercentage"
      aggregation      = "Average"
      operator         = "GreaterThan"
      threshold        = 80
    }
    memory-high = {
      scopes           = [module.app.service_plan_id]
      description      = "Memory greater than 80 percent."
      severity         = 2
      frequency        = "PT5M"
      window_size      = "PT15M"
      metric_namespace = "Microsoft.Web/serverfarms"
      metric_name      = "MemoryPercentage"
      aggregation      = "Average"
      operator         = "GreaterThan"
      threshold        = 80
    }
    http-5xx = {
      scopes           = [module.app.id]
      description      = "HTTP 5xx responses detected."
      severity         = 2
      frequency        = "PT5M"
      window_size      = "PT15M"
      metric_namespace = "Microsoft.Web/sites"
      metric_name      = "Http5xx"
      aggregation      = "Total"
      operator         = "GreaterThan"
      threshold        = 5
    }
  }
  scheduled_query_alerts = {
    availability-failure = {
      scopes                                   = [module.law.id]
      description                              = "Availability failures detected for the web app."
      severity                                 = 2
      evaluation_frequency                     = "PT5M"
      window_duration                          = "PT15M"
      query                                    = "AppServiceHTTPLogs | where ScStatus >= 500 | summarize FailedRequests = count()"
      time_aggregation_method                  = "Total"
      operator                                 = "GreaterThan"
      threshold                                = 5
      minimum_failing_periods_to_trigger_alert = 1
      number_of_evaluation_periods             = 1
    }
    container-restart = {
      scopes                                   = [module.law.id]
      description                              = "Container restart messages detected in App Service console logs."
      severity                                 = 2
      evaluation_frequency                     = "PT5M"
      window_duration                          = "PT15M"
      query                                    = "AppServiceConsoleLogs | where ResultDescription has_any ('restart', 'restarted', 'crash') | summarize RestartEvents = count()"
      time_aggregation_method                  = "Total"
      operator                                 = "GreaterThan"
      threshold                                = 0
      minimum_failing_periods_to_trigger_alert = 1
      number_of_evaluation_periods             = 1
    }
  }
}

# Subscription budget notifications provide cost guardrails per environment.
module "budget" {
  source          = "../../modules/budget-alerts"
  name            = "budget-${var.workload}-${var.environment}"
  subscription_id = var.subscription_id
  amount          = var.budget_amount
  start_date      = "2026-01-01T00:00:00Z"
  contact_emails  = var.budget_contact_emails
}

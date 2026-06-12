# Defines the configurable inputs for this reusable module.
variable "profile_name" { type = string }
variable "resource_group_name" { type = string }
variable "sku_name" {
  type    = string
  default = "Premium_AzureFrontDoor"
  validation {
    condition     = contains(["Standard_AzureFrontDoor", "Premium_AzureFrontDoor"], var.sku_name)
    error_message = "sku_name must be Standard_AzureFrontDoor or Premium_AzureFrontDoor."
  }
}
variable "waf_policy_id" {
  type    = string
  default = null
}
variable "applications" {
  type = map(object({
    endpoint_name            = string
    origin_group_name        = string
    route_name               = string
    patterns_to_match        = optional(list(string), ["/*"])
    forwarding_protocol      = optional(string, "HttpsOnly")
    session_affinity_enabled = optional(bool, false)
    load_balancing = optional(object({
      sample_size                 = optional(number, 4)
      successful_samples_required = optional(number, 3)
    }), {})
    health_probe = optional(object({
      interval_in_seconds = optional(number, 100)
      path                = optional(string, "/health")
      protocol            = optional(string, "Https")
      request_type        = optional(string, "GET")
    }), {})
    origins = map(object({
      name               = string
      host_name          = string
      origin_host_header = optional(string)
      http_port          = optional(number, 80)
      https_port         = optional(number, 443)
      priority           = optional(number, 1)
      weight             = optional(number, 1000)
      private_link = optional(object({
        target_id       = string
        location        = string
        target_type     = optional(string, "sites")
        request_message = optional(string)
      }))
    }))
  }))
}
variable "tags" {
  type    = map(string)
  default = {}
}

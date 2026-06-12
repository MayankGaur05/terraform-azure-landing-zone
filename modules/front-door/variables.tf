# Defines the configurable inputs for this reusable module.
variable "profile_name" { type = string }
variable "resource_group_name" { type = string }
variable "sku_name" {
  type    = string
  default = "Premium_AzureFrontDoor"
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
    load_balancing           = optional(any, {})
    health_probe             = optional(any, {})
    origins                  = map(any)
  }))
}
variable "tags" {
  type    = map(string)
  default = {}
}

# Defines the configurable inputs for this reusable module.
variable "name" { type = string }
variable "resource_group_name" { type = string }
variable "sku_name" {
  type    = string
  default = "Premium_AzureFrontDoor"
}
variable "default_rule_set_version" {
  type    = string
  default = "2.1"
}
variable "bot_manager_rule_set_version" {
  type    = string
  default = "1.0"
}
variable "rate_limit_enabled" {
  type    = bool
  default = true
}
variable "rate_limit_duration_in_minutes" {
  type    = number
  default = 1
}
variable "rate_limit_threshold" {
  type    = number
  default = 100
}
variable "geo_block_countries" {
  type    = list(string)
  default = []
}
variable "ip_allow_list" {
  type    = list(string)
  default = []
}
variable "ip_deny_list" {
  type    = list(string)
  default = []
}

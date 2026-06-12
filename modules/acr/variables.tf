# Defines the configurable inputs for this reusable module.
variable "name" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "retention_days" {
  type    = number
  default = 30
}
variable "content_trust_enabled" {
  type    = bool
  default = true
}
variable "quarantine_policy_enabled" {
  type    = bool
  default = false
}
variable "tags" {
  type    = map(string)
  default = {}
}

variable "sku" {
  type    = string
  default = "Premium"
}

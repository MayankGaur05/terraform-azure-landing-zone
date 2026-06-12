# Defines the configurable inputs for this reusable module.
variable "application" { type = string }
variable "environment" { type = string }
variable "owner" { type = string }
variable "cost_center" { type = string }
variable "business_unit" { type = string }
variable "managed_by" {
  type    = string
  default = "terraform"
}
variable "criticality" { type = string }
variable "data_classification" { type = string }
variable "created_by" { type = string }
variable "extra_tags" {
  type    = map(string)
  default = {}
}

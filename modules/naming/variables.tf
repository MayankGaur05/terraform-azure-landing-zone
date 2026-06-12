# Defines the configurable inputs for this reusable module.
variable "workload" {
  type        = string
  description = "CAF workload/application name."
}

variable "environment" {
  type        = string
  description = "Environment name such as dev, test, or prod."
}

variable "region" {
  type        = string
  description = "Short Azure region code, for example ci."
}

variable "instance" {
  type        = string
  default     = "001"
  description = "Three digit deployment instance."
}

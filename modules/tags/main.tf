# Builds the required enterprise tag set and merges optional workload-specific tags.
locals {
  # Required enterprise governance tags are centralized here so every resource gets the same metadata shape.
  tags = merge({
    Application        = var.application
    Environment        = var.environment
    Owner              = var.owner
    CostCenter         = var.cost_center
    BusinessUnit       = var.business_unit
    ManagedBy          = var.managed_by
    Criticality        = var.criticality
    DataClassification = var.data_classification
    CreatedBy          = var.created_by
  }, var.extra_tags)
}

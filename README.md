# Terraform Landing Zone

Enterprise Azure landing zone scaffold aligned to CAF, Azure Well-Architected guidance, and Terraform module reuse.

## Environments

- `environments/dev`
- `environments/test`
- `environments/prod`
- `environments/stage`

Use separate state per environment. Do not use Terraform workspaces.

## Validate

```powershell
terraform fmt -recursive
terraform -chdir=environments/dev init
terraform -chdir=environments/dev validate
terraform -chdir=environments/dev plan
```

Before planning, replace placeholder subscription IDs, backend configuration, notification emails, and container image values in each `terraform.tfvars`.

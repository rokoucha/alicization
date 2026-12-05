resource "tfe_organization" "organization" {
  email                               = var.TFC_ORGANIZATION_EMAIL
  name                                = "rokoucha"
  speculative_plan_management_enabled = false
}

# project = GitHub リポジトリ。workspace の定義から集めて作る。
resource "tfe_project" "this" {
  for_each = toset([for workspace in values(local.workspace_settings) : workspace.project])

  name         = each.key
  organization = tfe_organization.organization.name
}

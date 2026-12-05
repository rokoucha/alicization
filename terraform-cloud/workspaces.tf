locals {
  github_app_installation_id = "ghain-xjmjBBumtkKgKZej"
  default_repository         = "rokoucha/alicization"
  default_terraform_version  = trimspace(file("${path.module}/../.terraform-version"))
  discord_notification_triggers = [
    "run:errored",
    "run:needs_attention",
  ]

  # キーは workspace 名。命名は <repo>-<component>（リポジトリの workspace が1つなら <repo>）。
  # project はリポジトリ名になる（repository の既定値はこのリポジトリ）。
  # 他リポジトリの IaC を載せる例:
  #   myapp = {
  #     repository        = "rokoucha/myapp"
  #     working_directory = "infra"
  #   }
  workspaces = {
    alicization-aws = {
      working_directory = "aws"
      variables = {
        TFC_AWS_PROVIDER_AUTH = {
          category = "env"
          value    = "true"
        }
        TFC_AWS_RUN_ROLE_ARN = {
          category             = "env"
          ignore_value_changes = true
        }
      }
    }
    alicization-cloudflare = {
      working_directory = "cloudflare"
      variables = {
        CLOUDFLARE_API_TOKEN = {
          category  = "env"
          sensitive = true
        }
      }
    }
    alicization-mackerel = {
      working_directory = "mackerel"
      variables = {
        WATCHDOGS_WEBHOOK_URL = {
          category             = "terraform"
          ignore_value_changes = true
        }
        MACKEREL_API_KEY = {
          category  = "env"
          sensitive = true
        }
        MIRAKURUN_MONITOR_AUTHORIZATION_HEADER = {
          category  = "terraform"
          sensitive = true
        }
      }
    }
    # この workspace の名前は自分の run では変えられない（run 中の改名を TFC が拒否する）ので、改名するときは UI か API で行う
    alicization-terraform-cloud = {
      working_directory = "terraform-cloud"
      # .terraform-version を読んで全 workspace のバージョンを決めるため、その変更でも run する
      extra_trigger_patterns = ["/.terraform-version"]
      variables = {
        TFC_ORGANIZATION_EMAIL = {
          category             = "terraform"
          ignore_value_changes = true
        }
        TFE_TOKEN = {
          category  = "env"
          sensitive = true
        }
        DISCORD_NOTIFICATION_WEBHOOK_URL = {
          category  = "terraform"
          sensitive = true
        }
      }
    }
  }

  # try() は属性名の書き間違いを黙って既定値にしてしまうので、未知の属性は tfe_workspace の precondition で弾く
  workspace_attributes = ["repository", "terraform_version", "working_directory", "extra_trigger_patterns", "variables"]
  variable_attributes  = ["category", "value", "sensitive", "ignore_value_changes"]

  workspace_settings = {
    for name, workspace in local.workspaces : name => {
      project           = element(split("/", try(workspace.repository, local.default_repository)), 1)
      repository        = try(workspace.repository, local.default_repository)
      terraform_version = try(workspace.terraform_version, local.default_terraform_version)
      working_directory = workspace.working_directory
      trigger_patterns = concat(
        [workspace.working_directory == "" ? "/**/*" : "/${workspace.working_directory}/**/*"],
        try(workspace.extra_trigger_patterns, []),
      )
    }
  }

  workspace_variables = merge([
    for workspace_name, workspace in local.workspaces : {
      for variable_name, variable in try(workspace.variables, {}) :
      "${workspace_name}/${variable_name}" => merge(variable, {
        key            = variable_name
        workspace_name = workspace_name
      })
    }
  ]...)

  managed_workspace_variables = {
    for key, variable in local.workspace_variables :
    key => variable
    if !try(variable.ignore_value_changes, false)
  }

  ignored_workspace_variables = {
    for key, variable in local.workspace_variables :
    key => variable
    if try(variable.ignore_value_changes, false)
  }
}

resource "tfe_workspace" "this" {
  for_each = local.workspace_settings

  name              = each.key
  organization      = tfe_organization.organization.name
  project_id        = tfe_project.this[each.value.project].id
  queue_all_runs    = false
  terraform_version = each.value.terraform_version
  working_directory = each.value.working_directory
  auto_apply        = true
  trigger_patterns  = each.value.trigger_patterns

  vcs_repo {
    github_app_installation_id = local.github_app_installation_id
    identifier                 = each.value.repository
  }

  lifecycle {
    precondition {
      condition     = length(setsubtract(keys(local.workspaces[each.key]), local.workspace_attributes)) == 0
      error_message = "Unknown attributes in workspace ${each.key}: ${join(", ", setsubtract(keys(local.workspaces[each.key]), local.workspace_attributes))}"
    }
    precondition {
      condition = alltrue([
        for variable in values(try(local.workspaces[each.key].variables, {})) :
        length(setsubtract(keys(variable), local.variable_attributes)) == 0
      ])
      error_message = "Unknown variable attributes in workspace ${each.key}. Allowed: ${join(", ", local.variable_attributes)}"
    }
    precondition {
      condition     = can(regex("^[^/]+/[^/]+$", each.value.repository))
      error_message = "repository of workspace ${each.key} must be <owner>/<name>: ${each.value.repository}"
    }
  }
}

resource "tfe_notification_configuration" "discord" {
  for_each = local.workspaces

  destination_type = "slack"
  enabled          = true
  name             = "Discord"
  triggers         = local.discord_notification_triggers
  url              = var.DISCORD_NOTIFICATION_WEBHOOK_URL
  workspace_id     = tfe_workspace.this[each.key].id
}

resource "tfe_variable" "managed" {
  for_each = local.managed_workspace_variables

  category     = each.value.category
  key          = each.value.key
  sensitive    = try(each.value.sensitive, false)
  value        = try(each.value.value, null)
  workspace_id = tfe_workspace.this[each.value.workspace_name].id
}

resource "tfe_variable" "ignored" {
  for_each = local.ignored_workspace_variables

  category     = each.value.category
  key          = each.value.key
  sensitive    = try(each.value.sensitive, false)
  value        = try(each.value.value, null)
  workspace_id = tfe_workspace.this[each.value.workspace_name].id

  lifecycle {
    ignore_changes = [value]
  }
}

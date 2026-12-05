# workspace 改名（<component> → alicization-<component>）用。適用後に削除する。

moved {
  from = tfe_project.alicization
  to   = tfe_project.this["alicization"]
}

moved {
  from = tfe_workspace.this["aws"]
  to   = tfe_workspace.this["alicization-aws"]
}

moved {
  from = tfe_notification_configuration.discord["aws"]
  to   = tfe_notification_configuration.discord["alicization-aws"]
}

moved {
  from = tfe_workspace.this["cloudflare"]
  to   = tfe_workspace.this["alicization-cloudflare"]
}

moved {
  from = tfe_notification_configuration.discord["cloudflare"]
  to   = tfe_notification_configuration.discord["alicization-cloudflare"]
}

moved {
  from = tfe_workspace.this["mackerel"]
  to   = tfe_workspace.this["alicization-mackerel"]
}

moved {
  from = tfe_notification_configuration.discord["mackerel"]
  to   = tfe_notification_configuration.discord["alicization-mackerel"]
}

moved {
  from = tfe_workspace.this["terraform-cloud"]
  to   = tfe_workspace.this["alicization-terraform-cloud"]
}

moved {
  from = tfe_notification_configuration.discord["terraform-cloud"]
  to   = tfe_notification_configuration.discord["alicization-terraform-cloud"]
}

moved {
  from = tfe_variable.managed["aws/TFC_AWS_PROVIDER_AUTH"]
  to   = tfe_variable.managed["alicization-aws/TFC_AWS_PROVIDER_AUTH"]
}

moved {
  from = tfe_variable.managed["cloudflare/CLOUDFLARE_API_TOKEN"]
  to   = tfe_variable.managed["alicization-cloudflare/CLOUDFLARE_API_TOKEN"]
}

moved {
  from = tfe_variable.managed["mackerel/MACKEREL_API_KEY"]
  to   = tfe_variable.managed["alicization-mackerel/MACKEREL_API_KEY"]
}

moved {
  from = tfe_variable.managed["mackerel/MIRAKURUN_MONITOR_AUTHORIZATION_HEADER"]
  to   = tfe_variable.managed["alicization-mackerel/MIRAKURUN_MONITOR_AUTHORIZATION_HEADER"]
}

moved {
  from = tfe_variable.managed["terraform-cloud/TFE_TOKEN"]
  to   = tfe_variable.managed["alicization-terraform-cloud/TFE_TOKEN"]
}

moved {
  from = tfe_variable.managed["terraform-cloud/DISCORD_NOTIFICATION_WEBHOOK_URL"]
  to   = tfe_variable.managed["alicization-terraform-cloud/DISCORD_NOTIFICATION_WEBHOOK_URL"]
}

moved {
  from = tfe_variable.ignored["aws/TFC_AWS_RUN_ROLE_ARN"]
  to   = tfe_variable.ignored["alicization-aws/TFC_AWS_RUN_ROLE_ARN"]
}

moved {
  from = tfe_variable.ignored["mackerel/WATCHDOGS_WEBHOOK_URL"]
  to   = tfe_variable.ignored["alicization-mackerel/WATCHDOGS_WEBHOOK_URL"]
}

moved {
  from = tfe_variable.ignored["terraform-cloud/TFC_ORGANIZATION_EMAIL"]
  to   = tfe_variable.ignored["alicization-terraform-cloud/TFC_ORGANIZATION_EMAIL"]
}

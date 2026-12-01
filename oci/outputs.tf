output "github_oidc_client_identifier" {
  value     = module.identity.github_oidc_client_identifier
  sensitive = true
}

output "github_oidc_app_name" {
  value     = module.identity.github_oidc_app_name
  sensitive = true
}

output "github_bot_id" {
  value     = module.identity.github_bot_id
  sensitive = true
}

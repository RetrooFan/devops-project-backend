output "github_oidc_client_identifier" {
  value     = module.identity.github_oidc_client_identifier
  sensitive = true
}

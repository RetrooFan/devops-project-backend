output "github_oidc_client_identifier" {
  value     = "${oci_identity_domains_app.github_oidc_app.name}:${oci_identity_domains_app.github_oidc_app.client_secret}"
  sensitive = true
}

output "github_oidc_app_name" {
  value     = oci_identity_domains_app.github_oidc_app.name
  sensitive = true
}

output "github_bot_id" {
  value     = oci_identity_domains_user.github_bot.id
  sensitive = true
}

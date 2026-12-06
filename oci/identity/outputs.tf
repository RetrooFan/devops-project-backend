output "github_oidc_client_identifier" {
  value     = "${oci_identity_domains_app.github_oidc_app.name}:${oci_identity_domains_app.github_oidc_app.client_secret}"
  sensitive = true
}

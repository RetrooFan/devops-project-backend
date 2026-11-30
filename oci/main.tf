module "buckets" {
  source           = "./buckets"
  region           = var.region
  compartment_ocid = var.compartment_ocid
  bucket_name      = var.bucket_name
}

module "policies" {
  source           = "./policies"
  region           = var.region
  compartment_ocid = var.compartment_ocid
  bucket_name      = var.bucket_name
  github_env       = var.github_env
}

# ------------------

data "oci_identity_domains" "default" {
  compartment_id = var.compartment_ocid
  display_name   = "Default"
}

locals {
  idcs_endpoint = data.oci_identity_domains.default.domains[0].url
}

resource "oci_identity_domains_user" "github_bot" {
  idcs_endpoint = local.idcs_endpoint
  schemas = [
    "urn:ietf:params:scim:schemas:core:2.0:User",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:userState:User",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:OCITags",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:capabilities:User",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:user:User"
  ]

  user_name    = "github-tf-bot"
  display_name = "GitHub Actions Terraform Bot"
  active       = true

  name {
    family_name = "Bot"
    given_name  = "GitHub Actions"
  }

  emails {
    value   = "github-tf-bot@example.com"
    type    = "work"
    primary = true
  }

  urnietfparamsscimschemasoracleidcsextensionuser_user {
    service_user = true
  }
}

resource "oci_identity_domains_group" "terraform_deployers" {
  idcs_endpoint = local.idcs_endpoint
  schemas = [
    "urn:ietf:params:scim:schemas:core:2.0:Group",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:dynamic:Group",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:OCITags",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:group:Group"
  ]
  display_name = "Terraform-Deployers"

  attribute_sets = ["all"]

  members {
    value = oci_identity_domains_user.github_bot.id
    type  = "User"
  }
}

resource "oci_identity_policy" "terraform_deployers_policy" {
  compartment_id = var.compartment_ocid
  name           = "Terraform-Deployers-Policy"
  description    = "Uprawnienia do wdrażania infrastruktury z GitHub Actions"

  statements = [
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_deployers.display_name}' to manage all-resources in tenancy"
  ]
}

resource "oci_identity_domains_app" "github_oidc_app" {
  idcs_endpoint = local.idcs_endpoint
  schemas = [
    "urn:ietf:params:scim:schemas:oracle:idcs:App",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:OCITags"
  ]

  display_name = "github-oidc-exchange-client"
  description  = "Aplikacja OAuth do wymiany tokenów OIDC z GitHub Actions"
  active       = true

  based_on_template {
    value = "CustomWebAppTemplateId"
  }

  is_oauth_client = true
  client_type     = "confidential"

  allowed_grants = [
    "urn:ietf:params:oauth:grant-type:jwt-bearer"
  ]
}

output "github_oidc_client_identifier" {
  value     = "${oci_identity_domains_app.github_oidc_app.name}:${oci_identity_domains_app.github_oidc_app.client_secret}"
  sensitive = true
}

resource "oci_identity_domains_identity_propagation_trust" "github_trust" {
  idcs_endpoint = local.idcs_endpoint
  schemas       = ["urn:ietf:params:scim:schemas:oracle:idcs:IdentityPropagationTrust"]

  name        = "GitHubActionsTrust"
  description = "Zaufanie OIDC dla potoków GitHub Actions"
  type        = "JWT"
  active      = true

  issuer              = "https://token.actions.githubusercontent.com"
  public_key_endpoint = "https://token.actions.githubusercontent.com/.well-known/jwks"
  allow_impersonation = true

  oauth_clients = [
    oci_identity_domains_app.github_oidc_app.name
  ]

  attribute_sets = ["all"]

  impersonation_service_users {
    rule  = "sub eq repo:${var.github_org}/${var.github_repo}:environment:${var.github_env}"
    value = oci_identity_domains_user.github_bot.id
  }
}

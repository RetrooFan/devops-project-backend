# --------------------------------------------------------------------------------------------------

data "oci_identity_domains" "default" {
  compartment_id = var.compartment_ocid
  display_name   = "Default"
}

locals {
  idcs_endpoint = data.oci_identity_domains.default.domains[0].url
}

data "oci_identity_domains_apps" "github_oidc_app_dev" {
  idcs_endpoint = local.idcs_endpoint
  app_filter    = "displayName eq \"github-oidc-exchange-client-dev\""
}

data "oci_identity_domains_apps" "github_oidc_app_staging" {
  idcs_endpoint = local.idcs_endpoint
  app_filter    = "displayName eq \"github-oidc-exchange-client-staging\""
}

resource "oci_identity_domains_app" "github_oidc_app" {
  idcs_endpoint = local.idcs_endpoint
  schemas = [
    "urn:ietf:params:scim:schemas:oracle:idcs:App",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:OCITags"
  ]

  display_name = "github-oidc-exchange-client-${var.env_name}"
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

# --------------------------------------------------------------------------------------------------

data "oci_identity_domains_users" "github_backend_bot_dev" {
  idcs_endpoint = local.idcs_endpoint
  user_filter   = "userName eq \"github-backend-bot-dev\""
}

data "oci_identity_domains_users" "github_backend_bot_staging" {
  idcs_endpoint = local.idcs_endpoint
  user_filter   = "userName eq \"github-backend-bot-staging\""
}

resource "oci_identity_domains_user" "github_backend_bot" {
  idcs_endpoint = local.idcs_endpoint
  schemas = [
    "urn:ietf:params:scim:schemas:core:2.0:User",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:userState:User",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:OCITags",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:capabilities:User",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:user:User"
  ]

  user_name    = "github-backend-bot-${var.env_name}"
  display_name = "GitHub Actions Terraform Bot"
  active       = true

  name {
    family_name = "Bot"
    given_name  = "GitHub Actions"
  }

  urnietfparamsscimschemasoracleidcsextensionuser_user {
    service_user = true
  }
}

resource "oci_identity_domains_group" "terraform_backend_deployers" {
  idcs_endpoint = local.idcs_endpoint
  schemas = [
    "urn:ietf:params:scim:schemas:core:2.0:Group",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:OCITags",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:group:Group"
  ]
  display_name = "Terraform-Backend-Deployers-${var.env_name}"

  attribute_sets = ["all"]

  members {
    value = oci_identity_domains_user.github_backend_bot.id
    type  = "User"
  }
}

resource "oci_identity_policy" "terraform_backend_deployers_policy" {
  compartment_id = var.compartment_ocid
  name           = "Terraform-Backend-Deployers-Policy-${var.env_name}"
  description    = "Uprawnienia do wdrażania infrastruktury z GitHub Actions"

  statements = [
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_backend_deployers.display_name}' to manage objects in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_backend_deployers.display_name}' to read buckets in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_backend_deployers.display_name}' to read objectstorage-namespaces in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_backend_deployers.display_name}' to manage domains in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_backend_deployers.display_name}' to manage policies in tenancy"
  ]
}

# --------------------------------------------------------------------------------------------------

data "oci_identity_domains_users" "github_infra_bot_dev" {
  idcs_endpoint = local.idcs_endpoint
  user_filter   = "userName eq \"github-infra-bot-dev\""
}

data "oci_identity_domains_users" "github_infra_bot_staging" {
  idcs_endpoint = local.idcs_endpoint
  user_filter   = "userName eq \"github-infra-bot-staging\""
}

resource "oci_identity_domains_user" "github_infra_bot" {
  idcs_endpoint = local.idcs_endpoint
  schemas = [
    "urn:ietf:params:scim:schemas:core:2.0:User",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:userState:User",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:OCITags",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:capabilities:User",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:user:User"
  ]

  user_name    = "github-infra-bot-${var.env_name}"
  display_name = "GitHub Actions Terraform Bot"
  active       = true

  name {
    family_name = "Bot"
    given_name  = "GitHub Actions"
  }

  urnietfparamsscimschemasoracleidcsextensionuser_user {
    service_user = true
  }
}

resource "oci_identity_domains_group" "terraform_infra_deployers" {
  idcs_endpoint = local.idcs_endpoint
  schemas = [
    "urn:ietf:params:scim:schemas:core:2.0:Group",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:OCITags",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:group:Group"
  ]
  display_name = "Terraform-Infra-Deployers-${var.env_name}"

  attribute_sets = ["all"]

  members {
    value = oci_identity_domains_user.github_infra_bot.id
    type  = "User"
  }
}

resource "oci_identity_policy" "terraform_infra_deployers_policy" {
  compartment_id = var.compartment_ocid
  name           = "Terraform-Infra-Deployers-Policy-${var.env_name}"
  description    = "Uprawnienia do wdrażania infrastruktury z GitHub Actions"

  statements = [
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_infra_deployers.display_name}' to manage objects in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_infra_deployers.display_name}' to read buckets in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_infra_deployers.display_name}' to read objectstorage-namespaces in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_infra_deployers.display_name}' to manage domains in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_infra_deployers.display_name}' to manage policies in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_infra_deployers.display_name}' to manage vcns in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_infra_deployers.display_name}' to manage internet-gateways in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_infra_deployers.display_name}' to manage route-tables in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_infra_deployers.display_name}' to manage security-lists in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_infra_deployers.display_name}' to manage subnets in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_infra_deployers.display_name}' to read instance-images in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_infra_deployers.display_name}' to manage instances in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_infra_deployers.display_name}' to manage vnics in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_infra_deployers.display_name}' to use private-ips in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_infra_deployers.display_name}' to manage public-ips in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_infra_deployers.display_name}' to manage volumes in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_infra_deployers.display_name}' to manage volume-attachments in tenancy"
  ]
}

# --------------------------------------------------------------------------------------------------

resource "oci_identity_domains_identity_propagation_trust" "github_trust" {
  count = var.env_name == "prod" ? 1 : 0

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
    data.oci_identity_domains_apps.github_oidc_app_dev.apps[0].name,
    data.oci_identity_domains_apps.github_oidc_app_staging.apps[0].name,
    oci_identity_domains_app.github_oidc_app.name
  ]

  attribute_sets = ["all"]

  impersonation_service_users {
    rule  = "sub eq repo:${var.github_org}/${var.github_repo}:environment:dev"
    value = data.oci_identity_domains_users.github_backend_bot_dev.users[0].id
  }

  impersonation_service_users {
    rule  = "sub eq repo:${var.github_org}/${var.github_repo2}:environment:dev"
    value = data.oci_identity_domains_users.github_infra_bot_dev.users[0].id
  }

  impersonation_service_users {
    rule  = "sub eq repo:${var.github_org}/${var.github_repo}:environment:staging"
    value = data.oci_identity_domains_users.github_backend_bot_staging.users[0].id
  }

  impersonation_service_users {
    rule  = "sub eq repo:${var.github_org}/${var.github_repo2}:environment:staging"
    value = data.oci_identity_domains_users.github_infra_bot_staging.users[0].id
  }

  impersonation_service_users {
    rule  = "sub eq repo:${var.github_org}/${var.github_repo}:environment:prod"
    value = oci_identity_domains_user.github_backend_bot.id
  }

  impersonation_service_users {
    rule  = "sub eq repo:${var.github_org}/${var.github_repo2}:environment:prod"
    value = oci_identity_domains_user.github_infra_bot.id
  }

  impersonation_service_users {
    rule  = "sub eq repo:${var.github_org}/${var.github_repo}:environment:prod-plan"
    value = oci_identity_domains_user.github_backend_bot.id
  }

  impersonation_service_users {
    rule  = "sub eq repo:${var.github_org}/${var.github_repo2}:environment:prod-plan"
    value = oci_identity_domains_user.github_infra_bot.id
  }
}

output "github_oidc_client_identifier" {
  value     = "${oci_identity_domains_app.github_oidc_app.name}:${oci_identity_domains_app.github_oidc_app.client_secret}"
  sensitive = true
}

# --------------------------------------------------------------------------------------------------

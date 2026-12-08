resource "oci_identity_policy" "objectstorage_service_policy" {
  compartment_id = var.compartment_ocid
  name           = "objectstorage-frankfurt-service-policy-${var.env_name}"
  description    = "Uprawnienia dla usługi Object Storage w regionie Frankfurt"

  statements = [
    "Allow service objectstorage-eu-frankfurt-1 to manage object-family in tenancy where target.bucket.name='${var.bucket_name}'"
  ]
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

  user_name    = "github-tf-bot-${var.env_name}"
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

resource "oci_identity_domains_group" "terraform_deployers" {
  idcs_endpoint = local.idcs_endpoint
  schemas = [
    "urn:ietf:params:scim:schemas:core:2.0:Group",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:OCITags",
    "urn:ietf:params:scim:schemas:oracle:idcs:extension:group:Group"
  ]
  display_name = "Terraform-Deployers-${var.env_name}"

  attribute_sets = ["all"]

  members {
    value = oci_identity_domains_user.github_bot.id
    type  = "User"
  }
}

resource "oci_identity_policy" "terraform_deployers_policy" {
  compartment_id = var.compartment_ocid
  name           = "Terraform-Deployers-Policy-${var.env_name}"
  description    = "Uprawnienia do wdrażania infrastruktury z GitHub Actions"

  statements = [
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_deployers.display_name}' to manage object-family in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_deployers.display_name}' to manage domains in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_deployers.display_name}' to manage policies in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_deployers.display_name}' to manage vcns in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_deployers.display_name}' to manage internet-gateways in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_deployers.display_name}' to manage route-tables in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_deployers.display_name}' to manage security-lists in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_deployers.display_name}' to manage subnets in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_deployers.display_name}' to read instance-images in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_deployers.display_name}' to manage instances in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_deployers.display_name}' to manage vnics in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_deployers.display_name}' to use private-ips in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_deployers.display_name}' to manage public-ips in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_deployers.display_name}' to manage volumes in tenancy",
    "Allow group 'Default'/'${oci_identity_domains_group.terraform_deployers.display_name}' to manage volume-attachments in tenancy"
  ]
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

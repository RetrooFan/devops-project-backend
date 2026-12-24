module "objectstorage" {
  source           = "./objectstorage"
  compartment_ocid = var.compartment_ocid
  bucket_name      = var.bucket_name
}

module "identity" {
  source           = "./identity"
  compartment_ocid = var.compartment_ocid
  env_name         = var.env_name
  bucket_name      = var.bucket_name
  github_org       = var.github_org
  github_repo      = var.github_repo
  github_repo2     = var.github_repo2
}

output "github_oidc_client_identifier" {
  value     = module.identity.github_oidc_client_identifier
  sensitive = true
}

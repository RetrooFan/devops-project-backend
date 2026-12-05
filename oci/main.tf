module "objectstorage" {
  source           = "./objectstorage"
  compartment_ocid = var.compartment_ocid
  bucket_name      = var.bucket_name
}

module "identity" {
  source              = "./identity"
  region              = var.region
  compartment_ocid    = var.compartment_ocid
  env_name            = var.env_name
  bucket_name         = var.bucket_name
  bucket_name_dev     = var.bucket_name_dev
  bucket_name_staging = var.bucket_name_staging
  namespace           = var.namespace
  github_org          = var.github_org
  github_repo         = var.github_repo
  github_repo2        = var.github_repo2
}

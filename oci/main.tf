module "objectstorage" {
  source           = "./objectstorage"
  region           = var.region
  compartment_ocid = var.compartment_ocid
  bucket_name      = var.bucket_name
}

module "identity" {
  source           = "./identity"
  region           = var.region
  compartment_ocid = var.compartment_ocid
  bucket_name      = var.bucket_name
  github_org       = var.github_org
  github_repo      = var.github_repo
  github_env       = var.github_env
}

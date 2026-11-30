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

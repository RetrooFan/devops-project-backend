module "objectstorage" {
  source           = "./objectstorage"
  compartment_ocid = var.compartment_ocid
  bucket_name      = var.bucket_name
}

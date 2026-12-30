resource "oci_identity_policy" "objectstorage_service_policy" {
  compartment_id = var.compartment_ocid
  name           = "objectstorage-frankfurt-service-policy-${var.env_name}"
  description    = "Uprawnienia dla usługi Object Storage w regionie Frankfurt"

  statements = [
    "Allow service objectstorage-eu-frankfurt-1 to manage objects in tenancy where target.bucket.name='${var.bucket_name}-${var.env_name}'",
    "Allow service objectstorage-eu-frankfurt-1 to read buckets in tenancy where target.bucket.name='${var.bucket_name}-${var.env_name}'"
  ]
}

data "oci_objectstorage_namespace" "ns" {
  compartment_id = var.compartment_ocid
}

resource "oci_objectstorage_bucket" "main_bucket" {
  compartment_id = var.compartment_ocid
  namespace      = data.oci_objectstorage_namespace.ns.namespace
  name           = "${var.bucket_name}-${var.env_name}"
  access_type    = "NoPublicAccess"
  storage_tier   = "Standard"
  versioning     = "Enabled"
}

resource "oci_objectstorage_object_lifecycle_policy" "state_lifecycle" {
  bucket    = oci_objectstorage_bucket.main_bucket.name
  namespace = data.oci_objectstorage_namespace.ns.namespace

  rules {
    name        = "delete-after-30-days"
    action      = "DELETE"
    is_enabled  = true
    target      = "previous-object-versions"
    time_amount = 30
    time_unit   = "DAYS"
  }
}

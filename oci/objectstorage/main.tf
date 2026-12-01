resource "oci_objectstorage_bucket" "main_bucket" {
  compartment_id = var.compartment_ocid
  namespace      = data.oci_objectstorage_namespace.ns.namespace
  name           = var.bucket_name
  access_type    = "NoPublicAccess"
  storage_tier   = "Standard"
  versioning     = "Enabled"
}

resource "oci_objectstorage_bucket" "main_bucket2" {
  compartment_id = var.compartment_ocid
  namespace      = data.oci_objectstorage_namespace.ns.namespace
  name           = "temp"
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

resource "oci_objectstorage_object_lifecycle_policy" "state_lifecycle2" {
  bucket    = oci_objectstorage_bucket.main_bucket2.name
  namespace = data.oci_objectstorage_namespace.ns.namespace

  rules {
    name        = "delete-after-31-days"
    action      = "DELETE"
    is_enabled  = true
    target      = "previous-object-versions"
    time_amount = 31
    time_unit   = "DAYS"
  }
}

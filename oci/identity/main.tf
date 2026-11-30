resource "oci_identity_policy" "objectstorage_service_policy" {
  compartment_id = var.compartment_ocid
  name           = "objectstorage-frankfurt-service-policy-${var.github_env}"
  description    = "Uprawnienia dla usługi Object Storage w regionie Frankfurt"

  statements = [
    "Allow service objectstorage-eu-frankfurt-1 to manage object-family in tenancy where target.bucket.name='${var.bucket_name}'"
  ]
}

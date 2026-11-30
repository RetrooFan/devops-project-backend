data "oci_identity_domains" "default" {
  compartment_id = var.compartment_ocid
  display_name   = "Default"
}

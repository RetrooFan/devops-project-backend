locals {
  idcs_endpoint = data.oci_identity_domains.default.domains[0].url
}

# Read-only data source to verify live OCI authentication without creating billable resources
data "oci_identity_availability_domains" "ads" {
  compartment_id = var.tenancy_ocid
}

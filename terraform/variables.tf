variable "oci_profile" {
  description = "Profile name inside ~/.oci/config"
  type        = string
  default     = "DEFAULT"
}

variable "tenancy_ocid" {
  description = "OCI Tenancy OCID"
  type        = string
}

variable "region" {
  description = "Target OCI region"
  type        = string
  default     = "ap-singapore-1"
}

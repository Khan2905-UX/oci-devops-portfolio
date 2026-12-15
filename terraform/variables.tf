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

variable "environment" {
  description = "Environment label for resource naming"
  type        = string
  default     = "dev"
}

variable "instance_shape" {
  description = "OCI compute shape (VM.Standard.E2.1.Micro is Always Free)"
  type        = string
  default     = "VM.Standard.E2.1.Micro"
}

variable "ssh_public_key_path" {
  description = "Local SSH public key to import onto the server"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

locals {
  env = "prod"
}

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
  description = "Accepted for tfvars reuse; prod stack always uses local.env = prod"
  type        = string
  default     = "prod"
}

variable "instance_shape" {
  description = "OCI compute shape (reused from tfvars)"
  type        = string
  default     = "VM.Standard.E5.Flex"
}

variable "ssh_public_key_path" {
  description = "Local SSH public key to import onto prod instances"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "cloudflare_api_token" {
  description = "Scoped Cloudflare API token (DNS Write for nazher.xyz)"
  type        = string
  sensitive   = true
}

variable "cloudflare_zone_id" {
  description = "Cloudflare Zone ID for nazher.xyz"
  type        = string
}

variable "prod_subdomain" {
  description = "Subdomain label for the Prod Load Balancer (prod -> prod.nazher.xyz)"
  type        = string
  default     = "prod"
}

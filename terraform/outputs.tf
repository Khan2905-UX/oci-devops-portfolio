output "region" {
  description = "Configured OCI region"
  value       = var.region
}

output "availability_domains" {
  description = "Available OCI Availability Domains in ap-singapore-1"
  value       = [for ad in data.oci_identity_availability_domains.ads.availability_domains : ad.name]
}

output "region" {
  description = "Configured OCI region"
  value       = var.region
}

output "availability_domains" {
  description = "Available OCI Availability Domains in ap-singapore-1"
  value       = [for ad in data.oci_identity_availability_domains.ads.availability_domains : ad.name]
}

output "ubuntu_image_used" {
  description = "Canonical Ubuntu 24.04 image selected by Terraform"
  value       = data.oci_core_images.ubuntu_2404.images[0].display_name
}

output "dev_server_public_ip" {
  description = "Public IP address of the Terraform-provisioned Dev server"
  value       = oci_core_instance.dev_server.public_ip
}

output "ssh_command" {
  description = "SSH command using your local ~/.ssh/id_ed25519 key"
  value       = "ssh ubuntu@${oci_core_instance.dev_server.public_ip}"
}

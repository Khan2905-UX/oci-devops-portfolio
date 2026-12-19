output "load_balancer_public_ip" {
  description = "Public entry IP of the OCI Flexible Load Balancer"
  value       = oci_load_balancer_load_balancer.prod_lb.ip_address_details[0].ip_address
}

output "prod_domain_url" {
  description = "Public HTTPS URL for Prod via Cloudflare"
  value       = "https://${var.prod_subdomain}.nazher.xyz"
}

output "bastion_public_ip" {
  description = "Public IP of the Bastion SSH jump host"
  value       = oci_core_instance.bastion.public_ip
}

output "app_server_private_ip" {
  description = "Private IP of the Application Server (no public IP)"
  value       = oci_core_instance.app_server.private_ip
}

output "data_server_private_ip" {
  description = "Private IP of the Isolated Data Server (no public IP)"
  value       = oci_core_instance.data_server.private_ip
}

output "ssh_app_command" {
  description = "SSH into the Private App Server via Bastion ProxyJump"
  value       = "ssh -J ubuntu@${oci_core_instance.bastion.public_ip} ubuntu@${oci_core_instance.app_server.private_ip}"
}

output "ssh_data_command" {
  description = "SSH into the Private Data Server via Bastion ProxyJump"
  value       = "ssh -J ubuntu@${oci_core_instance.bastion.public_ip} ubuntu@${oci_core_instance.data_server.private_ip}"
}

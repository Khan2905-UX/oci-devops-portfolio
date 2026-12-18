variable "cloudflare_api_token" {
  description = "Scoped Cloudflare API token (DNS Write for nazher.xyz)"
  type        = string
  sensitive   = true
}

variable "cloudflare_zone_id" {
  description = "Cloudflare Zone ID for nazher.xyz"
  type        = string
}

variable "dev_subdomain" {
  description = "Subdomain label for the Dev server (dev -> dev.nazher.xyz)"
  type        = string
  default     = "dev"
}

resource "cloudflare_dns_record" "dev_server" {
  zone_id = var.cloudflare_zone_id
  name    = "${var.dev_subdomain}.nazher.xyz"
  type    = "A"
  content = oci_core_instance.dev_server.public_ip
  ttl     = 1
  proxied = true
  comment = "Managed by Terraform - InfraWatch Dev Server"
}

output "dev_domain_url" {
  description = "Public HTTPS URL for the Dev server via Cloudflare"
  value       = "https://${var.dev_subdomain}.nazher.xyz"
}

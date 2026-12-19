resource "cloudflare_dns_record" "prod_lb" {
  zone_id = var.cloudflare_zone_id
  name    = "${var.prod_subdomain}.nazher.xyz"
  type    = "A"
  content = oci_load_balancer_load_balancer.prod_lb.ip_address_details[0].ip_address
  ttl     = 1
  proxied = true
  comment = "Managed by Terraform - InfraWatch Prod Load Balancer"
}

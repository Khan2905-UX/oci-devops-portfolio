resource "oci_load_balancer_load_balancer" "prod_lb" {
  compartment_id             = var.tenancy_ocid
  display_name               = "infrawatch-${local.env}-lb"
  shape                      = "flexible"
  subnet_ids                 = [oci_core_subnet.public.id]
  network_security_group_ids = [oci_core_network_security_group.lb.id]
  is_private                 = false

  shape_details {
    minimum_bandwidth_in_mbps = 10
    maximum_bandwidth_in_mbps = 10
  }
}

resource "oci_load_balancer_backend_set" "app_bs" {
  name             = "infrawatch-app-bs"
  load_balancer_id = oci_load_balancer_load_balancer.prod_lb.id
  policy           = "ROUND_ROBIN"

  health_checker {
    protocol          = "HTTP"
    port              = 3000
    url_path          = "/health"
    return_code       = 200
    interval_ms       = 10000
    timeout_in_millis = 3000
    retries           = 3
  }
}

resource "oci_load_balancer_backend" "app_backend" {
  load_balancer_id = oci_load_balancer_load_balancer.prod_lb.id
  backendset_name  = oci_load_balancer_backend_set.app_bs.name
  ip_address       = oci_core_instance.app_server.private_ip
  port             = 3000
}

resource "oci_load_balancer_listener" "http_listener" {
  load_balancer_id         = oci_load_balancer_load_balancer.prod_lb.id
  name                     = "http-listener"
  default_backend_set_name = oci_load_balancer_backend_set.app_bs.name
  port                     = 80
  protocol                 = "HTTP"
}

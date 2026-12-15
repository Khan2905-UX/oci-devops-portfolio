resource "oci_core_vcn" "dev_vcn" {
  compartment_id = var.tenancy_ocid
  cidr_blocks    = ["10.0.0.0/16"]
  display_name   = "infrawatch-${var.environment}-vcn"
  dns_label      = "infrawatch${var.environment}"
}

resource "oci_core_internet_gateway" "dev_igw" {
  compartment_id = var.tenancy_ocid
  vcn_id         = oci_core_vcn.dev_vcn.id
  display_name   = "infrawatch-${var.environment}-igw"
  enabled        = true
}

resource "oci_core_route_table" "dev_rt" {
  compartment_id = var.tenancy_ocid
  vcn_id         = oci_core_vcn.dev_vcn.id
  display_name   = "infrawatch-${var.environment}-rt"

  route_rules {
    network_entity_id = oci_core_internet_gateway.dev_igw.id
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
  }
}

resource "oci_core_security_list" "dev_sl" {
  compartment_id = var.tenancy_ocid
  vcn_id         = oci_core_vcn.dev_vcn.id
  display_name   = "infrawatch-${var.environment}-sl"

  egress_security_rules {
    protocol    = "all"
    destination = "0.0.0.0/0"
  }

  dynamic "ingress_security_rules" {
    for_each = toset([22, 80, 443, 3000])
    content {
      protocol = "6" # TCP
      source   = "0.0.0.0/0"
      tcp_options {
        min = ingress_security_rules.value
        max = ingress_security_rules.value
      }
    }
  }
}

resource "oci_core_subnet" "dev_subnet" {
  compartment_id             = var.tenancy_ocid
  vcn_id                     = oci_core_vcn.dev_vcn.id
  cidr_block                 = "10.0.1.0/24"
  display_name               = "infrawatch-${var.environment}-public-subnet"
  dns_label                  = "public"
  route_table_id             = oci_core_route_table.dev_rt.id
  security_list_ids          = [oci_core_security_list.dev_sl.id]
  prohibit_public_ip_on_vnic = false
}

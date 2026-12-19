data "oci_identity_availability_domains" "ads" {
  compartment_id = var.tenancy_ocid
}

resource "oci_core_vcn" "prod_vcn" {
  compartment_id = var.tenancy_ocid
  cidr_blocks    = ["10.1.0.0/16"]
  display_name   = "infrawatch-${local.env}-vcn"
  dns_label      = "infrawatchprod"
}

resource "oci_core_internet_gateway" "prod_igw" {
  compartment_id = var.tenancy_ocid
  vcn_id         = oci_core_vcn.prod_vcn.id
  display_name   = "infrawatch-${local.env}-igw"
  enabled        = true
}

resource "oci_core_nat_gateway" "prod_nat" {
  compartment_id = var.tenancy_ocid
  vcn_id         = oci_core_vcn.prod_vcn.id
  display_name   = "infrawatch-${local.env}-nat"
  block_traffic  = false
}

resource "oci_core_route_table" "public_rt" {
  compartment_id = var.tenancy_ocid
  vcn_id         = oci_core_vcn.prod_vcn.id
  display_name   = "infrawatch-${local.env}-public-rt"

  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_internet_gateway.prod_igw.id
  }
}

resource "oci_core_route_table" "private_rt" {
  compartment_id = var.tenancy_ocid
  vcn_id         = oci_core_vcn.prod_vcn.id
  display_name   = "infrawatch-${local.env}-private-rt"

  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_nat_gateway.prod_nat.id
  }
}

# Zero ingress rules here so NSGs strictly enforce layer-to-layer least privilege
resource "oci_core_security_list" "nsg_only_sl" {
  compartment_id = var.tenancy_ocid
  vcn_id         = oci_core_vcn.prod_vcn.id
  display_name   = "infrawatch-${local.env}-nsg-only-sl"

  egress_security_rules {
    destination = "0.0.0.0/0"
    protocol    = "all"
    stateless   = false
  }
}

resource "oci_core_subnet" "public" {
  compartment_id             = var.tenancy_ocid
  vcn_id                     = oci_core_vcn.prod_vcn.id
  cidr_block                 = "10.1.1.0/24"
  display_name               = "infrawatch-${local.env}-public-subnet"
  dns_label                  = "pub"
  prohibit_public_ip_on_vnic = false
  route_table_id             = oci_core_route_table.public_rt.id
  security_list_ids          = [oci_core_security_list.nsg_only_sl.id]
}

resource "oci_core_subnet" "private_app" {
  compartment_id             = var.tenancy_ocid
  vcn_id                     = oci_core_vcn.prod_vcn.id
  cidr_block                 = "10.1.2.0/24"
  display_name               = "infrawatch-${local.env}-app-subnet"
  dns_label                  = "app"
  prohibit_public_ip_on_vnic = true
  route_table_id             = oci_core_route_table.private_rt.id
  security_list_ids          = [oci_core_security_list.nsg_only_sl.id]
}

resource "oci_core_subnet" "private_data" {
  compartment_id             = var.tenancy_ocid
  vcn_id                     = oci_core_vcn.prod_vcn.id
  cidr_block                 = "10.1.3.0/24"
  display_name               = "infrawatch-${local.env}-data-subnet"
  dns_label                  = "data"
  prohibit_public_ip_on_vnic = true
  route_table_id             = oci_core_route_table.private_rt.id
  security_list_ids          = [oci_core_security_list.nsg_only_sl.id]
}

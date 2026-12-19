# --- 1. Entry Layer NSG (Load Balancer) ---
resource "oci_core_network_security_group" "lb" {
  compartment_id = var.tenancy_ocid
  vcn_id         = oci_core_vcn.prod_vcn.id
  display_name   = "infrawatch-${local.env}-lb-nsg"
}

resource "oci_core_network_security_group_security_rule" "lb_ingress_http" {
  network_security_group_id = oci_core_network_security_group.lb.id
  direction                 = "INGRESS"
  protocol                  = "6"
  source_type               = "CIDR_BLOCK"
  source                    = "0.0.0.0/0"
  description               = "Internet HTTP -> Load Balancer"

  tcp_options {
    destination_port_range {
      min = 80
      max = 80
    }
  }
}

resource "oci_core_network_security_group_security_rule" "lb_ingress_https" {
  network_security_group_id = oci_core_network_security_group.lb.id
  direction                 = "INGRESS"
  protocol                  = "6"
  source_type               = "CIDR_BLOCK"
  source                    = "0.0.0.0/0"
  description               = "Internet HTTPS -> Load Balancer"

  tcp_options {
    destination_port_range {
      min = 443
      max = 443
    }
  }
}

resource "oci_core_network_security_group_security_rule" "lb_egress_app" {
  network_security_group_id = oci_core_network_security_group.lb.id
  direction                 = "EGRESS"
  protocol                  = "6"
  destination_type          = "NETWORK_SECURITY_GROUP"
  destination               = oci_core_network_security_group.app.id
  description               = "Load Balancer -> App Server port 3000"

  tcp_options {
    destination_port_range {
      min = 3000
      max = 3000
    }
  }
}

# --- 2. Bastion Jump Host NSG ---
resource "oci_core_network_security_group" "bastion" {
  compartment_id = var.tenancy_ocid
  vcn_id         = oci_core_vcn.prod_vcn.id
  display_name   = "infrawatch-${local.env}-bastion-nsg"
}

resource "oci_core_network_security_group_security_rule" "bastion_ingress_ssh" {
  network_security_group_id = oci_core_network_security_group.bastion.id
  direction                 = "INGRESS"
  protocol                  = "6"
  source_type               = "CIDR_BLOCK"
  source                    = "0.0.0.0/0"
  description               = "SSH into Bastion jump host"

  tcp_options {
    destination_port_range {
      min = 22
      max = 22
    }
  }
}

# --- 3. Application Layer NSG (Private App Server) ---
resource "oci_core_network_security_group" "app" {
  compartment_id = var.tenancy_ocid
  vcn_id         = oci_core_vcn.prod_vcn.id
  display_name   = "infrawatch-${local.env}-app-nsg"
}

resource "oci_core_network_security_group_security_rule" "app_ingress_from_lb" {
  network_security_group_id = oci_core_network_security_group.app.id
  direction                 = "INGRESS"
  protocol                  = "6"
  source_type               = "NETWORK_SECURITY_GROUP"
  source                    = oci_core_network_security_group.lb.id
  description               = "Allow port 3000 ONLY from Load Balancer NSG"

  tcp_options {
    destination_port_range {
      min = 3000
      max = 3000
    }
  }
}

resource "oci_core_network_security_group_security_rule" "app_ingress_ssh_from_bastion" {
  network_security_group_id = oci_core_network_security_group.app.id
  direction                 = "INGRESS"
  protocol                  = "6"
  source_type               = "NETWORK_SECURITY_GROUP"
  source                    = oci_core_network_security_group.bastion.id
  description               = "Allow SSH ONLY from Bastion NSG"

  tcp_options {
    destination_port_range {
      min = 22
      max = 22
    }
  }
}

# --- 4. Data Layer NSG (Private Data Server) ---
resource "oci_core_network_security_group" "data" {
  compartment_id = var.tenancy_ocid
  vcn_id         = oci_core_vcn.prod_vcn.id
  display_name   = "infrawatch-${local.env}-data-nsg"
}

resource "oci_core_network_security_group_security_rule" "data_ingress_mysql" {
  network_security_group_id = oci_core_network_security_group.data.id
  direction                 = "INGRESS"
  protocol                  = "6"
  source_type               = "NETWORK_SECURITY_GROUP"
  source                    = oci_core_network_security_group.app.id
  description               = "Allow MySQL (3306) ONLY from App NSG"

  tcp_options {
    destination_port_range {
      min = 3306
      max = 3306
    }
  }
}

resource "oci_core_network_security_group_security_rule" "data_ingress_postgres" {
  network_security_group_id = oci_core_network_security_group.data.id
  direction                 = "INGRESS"
  protocol                  = "6"
  source_type               = "NETWORK_SECURITY_GROUP"
  source                    = oci_core_network_security_group.app.id
  description               = "Allow PostgreSQL (5432) ONLY from App NSG"

  tcp_options {
    destination_port_range {
      min = 5432
      max = 5432
    }
  }
}

resource "oci_core_network_security_group_security_rule" "data_ingress_mongo" {
  network_security_group_id = oci_core_network_security_group.data.id
  direction                 = "INGRESS"
  protocol                  = "6"
  source_type               = "NETWORK_SECURITY_GROUP"
  source                    = oci_core_network_security_group.app.id
  description               = "Allow MongoDB (27017) ONLY from App NSG"

  tcp_options {
    destination_port_range {
      min = 27017
      max = 27017
    }
  }
}

resource "oci_core_network_security_group_security_rule" "data_ingress_ssh_from_bastion" {
  network_security_group_id = oci_core_network_security_group.data.id
  direction                 = "INGRESS"
  protocol                  = "6"
  source_type               = "NETWORK_SECURITY_GROUP"
  source                    = oci_core_network_security_group.bastion.id
  description               = "Allow SSH ONLY from Bastion NSG"

  tcp_options {
    destination_port_range {
      min = 22
      max = 22
    }
  }
}

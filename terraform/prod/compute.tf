data "oci_core_images" "ubuntu_2404" {
  compartment_id           = var.tenancy_ocid
  operating_system         = "Canonical Ubuntu"
  operating_system_version = "24.04"
  shape                    = var.instance_shape
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"

  filter {
    name   = "display_name"
    values = ["^Canonical-Ubuntu-24\\.04-[0-9].*$"]
    regex  = true
  }
}

# --- Bastion Jump Host (Public Subnet) ---
resource "oci_core_instance" "bastion" {
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  compartment_id      = var.tenancy_ocid
  display_name        = "infrawatch-${local.env}-bastion"
  shape               = var.instance_shape

  dynamic "shape_config" {
    for_each = endswith(var.instance_shape, ".Flex") ? [1] : []
    content {
      ocpus         = 1
      memory_in_gbs = 2
    }
  }

  create_vnic_details {
    subnet_id        = oci_core_subnet.public.id
    assign_public_ip = true
    display_name     = "infrawatch-${local.env}-bastion-vnic"
    nsg_ids          = [oci_core_network_security_group.bastion.id]
  }

  source_details {
    source_type = "image"
    source_id   = data.oci_core_images.ubuntu_2404.images[0].id
  }

  metadata = {
    ssh_authorized_keys = trimspace(file(pathexpand(var.ssh_public_key_path)))
  }

  lifecycle {
    ignore_changes = [
      source_details,
      metadata,
    ]
  }
}

# --- Application Server (Private App Subnet - NO Public IP) ---
resource "oci_core_instance" "app_server" {
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  compartment_id      = var.tenancy_ocid
  display_name        = "infrawatch-${local.env}-app"
  shape               = var.instance_shape

  dynamic "shape_config" {
    for_each = endswith(var.instance_shape, ".Flex") ? [1] : []
    content {
      ocpus         = 1
      memory_in_gbs = 4
    }
  }

  create_vnic_details {
    subnet_id        = oci_core_subnet.private_app.id
    assign_public_ip = false
    display_name     = "infrawatch-${local.env}-app-vnic"
    nsg_ids          = [oci_core_network_security_group.app.id]
  }

  source_details {
    source_type = "image"
    source_id   = data.oci_core_images.ubuntu_2404.images[0].id
  }

  metadata = {
    ssh_authorized_keys = trimspace(file(pathexpand(var.ssh_public_key_path)))
    user_data           = filebase64("${path.module}/cloud-init-app.sh")
  }

  lifecycle {
    ignore_changes = [
      source_details,
      metadata,
    ]
  }
}

# --- Data Server (Private Data Subnet - NO Public IP) ---
resource "oci_core_instance" "data_server" {
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  compartment_id      = var.tenancy_ocid
  display_name        = "infrawatch-${local.env}-data"
  shape               = var.instance_shape

  dynamic "shape_config" {
    for_each = endswith(var.instance_shape, ".Flex") ? [1] : []
    content {
      ocpus         = 1
      memory_in_gbs = 4
    }
  }

  create_vnic_details {
    subnet_id        = oci_core_subnet.private_data.id
    assign_public_ip = false
    display_name     = "infrawatch-${local.env}-data-vnic"
    nsg_ids          = [oci_core_network_security_group.data.id]
  }

  source_details {
    source_type = "image"
    source_id   = data.oci_core_images.ubuntu_2404.images[0].id
  }

  metadata = {
    ssh_authorized_keys = trimspace(file(pathexpand(var.ssh_public_key_path)))
    user_data           = filebase64("${path.module}/cloud-init-data.sh")
  }

  lifecycle {
    ignore_changes = [
      source_details,
      metadata,
    ]
  }
}

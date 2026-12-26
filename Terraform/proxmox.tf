locals {
  talos_node_names         = sort(keys(var.nodes))
  talos_has_gpu_nodes      = anytrue([for node in var.nodes : node.gpu])
  talos_node_has_data_disk = { for node_name, node in var.nodes : node_name => node.data_disk_size != null }
  talos_node_data_disk_serial = {
    for node_name, node in var.nodes : node_name => format("lh-data-%d", node.vmid)
  }
  talos_node_ips = {
    for node_name, node in var.nodes : node_name => "192.168.1.${node.vmid}"
  }
}

provider "proxmox" {
  endpoint = var.proxmox_endpoint
  insecure = true # Self-signed cert
}

resource "proxmox_download_file" "talos_iso_base" {
  content_type = "iso"
  datastore_id = "local"
  node_name    = var.proxmox_node

  url       = data.talos_image_factory_urls.base_image.urls.iso
  file_name = "talos-${var.talos_version}-extensions-${data.talos_image_factory_urls.base_image.schematic_id}.iso"

  # The ISO only seeds a fresh install; talos_machine upgrades nodes from the installer image,
  # so a bump keeps the existing ISO and a from-scratch deploy downloads the current version.
  lifecycle {
    ignore_changes = [url, file_name]
  }
}

resource "proxmox_download_file" "talos_iso_gpu" {
  count = local.talos_has_gpu_nodes ? 1 : 0

  content_type = "iso"
  datastore_id = "local"
  node_name    = var.proxmox_node

  url       = data.talos_image_factory_urls.gpu_image.urls.iso
  file_name = "talos-${var.talos_version}-gpu-extensions-${data.talos_image_factory_urls.gpu_image.schematic_id}.iso"

  # The ISO only seeds a fresh install; talos_machine upgrades nodes from the installer image,
  # so a bump keeps the existing ISO and a from-scratch deploy downloads the current version.
  lifecycle {
    ignore_changes = [url, file_name]
  }
}

resource "proxmox_virtual_environment_vm" "talos" {
  for_each = var.nodes

  name        = each.key
  node_name   = var.proxmox_node
  vm_id       = each.value.vmid
  description = "TalosOS ${each.value.gpu ? "GPU " : ""}node for Kubernetes cluster"

  machine = "q35"
  bios    = "ovmf"
  # Proxmox appends ide0 whenever the ISO is swapped, and undoing it can make the provider reboot every VM undrained.
  boot_order = ["scsi0", "ide0"]

  operating_system {
    type = "l26"
  }

  tags = each.value.gpu ? ["talos", "kubernetes", "gpu"] : ["talos", "kubernetes"]

  cpu {
    cores = each.value.vcpus
    type  = "host"
  }

  memory {
    dedicated = each.value.memory
  }

  efi_disk {
    datastore_id = var.vm_os_datastore_id
    type         = "4m"
  }

  disk {
    datastore_id = var.vm_os_datastore_id
    interface    = "scsi0"
    size         = each.value.os_disk_size
    file_format  = "raw"
    discard      = "on"
    # writethrough syncs every guest write, so unpacking images starves etcd on this disk;
    # with none only the flushes etcd asks for wait.
    cache = "none"
  }

  dynamic "disk" {
    for_each = local.talos_node_has_data_disk[each.key] ? [1] : []
    content {
      datastore_id = var.vm_os_datastore_id
      interface    = "scsi1"
      size         = each.value.data_disk_size
      file_format  = "raw"
      discard      = "on"
      cache        = "writethrough"
      serial       = local.talos_node_data_disk_serial[each.key]
    }
  }

  cdrom {
    file_id   = each.value.gpu ? proxmox_download_file.talos_iso_gpu[0].id : proxmox_download_file.talos_iso_base.id
    interface = "ide0"
  }

  network_device {
    bridge = var.proxmox_cluster_bridge_name
  }

  initialization {
    datastore_id = var.vm_os_datastore_id

    ip_config {
      ipv4 {
        address = "${local.talos_node_ips[each.key]}/24"
        gateway = "192.168.1.1"
      }
    }
  }

  dynamic "hostpci" {
    for_each = each.value.gpu ? [1] : []
    content {
      device  = "hostpci0"
      mapping = each.value.gpu_device
      pcie    = true
      rombar  = true
    }
  }

  agent {
    enabled = true
    timeout = "60s"
  }

  # Host shutdown waits this long before hard-stopping the VM (Proxmox default 180s).
  # Talos drains first (up to 5 min, hardcoded) and then kubelet's graceful shutdown runs (up to 3 min).
  startup {
    down_delay = 600
  }

  # For live debugging via `qm terminal`.
  serial_device {}

  lifecycle {
    # cdrom is deliberately not ignored: the ISO is replaced on each talos_version
    # bump, and a stale reference only fails at the next reboot.
    ignore_changes = [
      efi_disk,
      initialization,
      tags,
      # Ansible passes the Pagewire printer to talos-2 as raw `usb0: host=` (Ansible/setup-proxmox.yaml).
      # Proxmox allows raw host= only for root@pam, so this API token can neither manage nor remove it.
      usb,
    ]

    precondition {
      condition     = !(each.value.data_disk_file_id != null && each.value.data_disk_size != null)
      error_message = "Set either data_disk_file_id (preserve existing data) or data_disk_size (create new data disk), not both."
    }
  }
}

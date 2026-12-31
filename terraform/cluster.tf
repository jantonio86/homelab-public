locals {
  cluster_nodes = {
    k3s-1 = { id = 121, ip = "10.1.30.17", memory = 4096 }
    k3s-2 = { id = 122, ip = "10.1.30.18", memory = 3072 }
    k3s-3 = { id = 123, ip = "10.1.30.19", memory = 3072 }
  }
}

resource "proxmox_virtual_environment_vm" "cluster" {
  for_each = local.cluster_nodes

  name            = each.key
  node_name       = "40-ProxMox"
  vm_id           = each.value.id
  stop_on_destroy = true

  cpu {
    cores = 2
    type  = "x86-64-v2-AES"
  }

  memory {
    dedicated = each.value.memory
  }

  disk {
    datastore_id = "local-lvm"
    import_from  = proxmox_download_file.debian.id
    interface    = "virtio0"
    size         = 20
  }

  network_device {
    bridge = "vmbr0"
  }

  serial_device {}

  initialization {
    datastore_id = "local-lvm"

    dns {
      servers = ["10.1.30.1"]
    }

    ip_config {
      ipv4 {
        address = "${each.value.ip}/24"
        gateway = "10.1.30.1"
      }
    }

    user_account {
      username = "joel"
      keys     = [trimspace(file(pathexpand("~/.ssh/id_ed25519.pub")))]
    }
  }
}

terraform {
  required_version = ">= 1.9"

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.127.0"
    }
  }
}

provider "proxmox" {
  endpoint = "https://10.1.30.10:8006/"
  insecure = true # Proxmox uses a self-signed certificate
}

resource "proxmox_download_file" "debian" {
  node_name    = "40-ProxMox"
  datastore_id = "local"
  content_type = "import"
  url          = "https://cloud.debian.org/images/cloud/trixie/latest/debian-13-genericcloud-amd64.qcow2"
  overwrite    = false
}

resource "proxmox_virtual_environment_vm" "app" {
  name            = "app01"
  node_name       = "40-ProxMox"
  vm_id           = 110
  stop_on_destroy = true

  cpu {
    cores = 2
    type  = "x86-64-v2-AES"
  }

  memory {
    dedicated = 4096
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
        address = "10.1.30.16/24"
        gateway = "10.1.30.1"
      }
    }

    user_account {
      username = "joel"
      keys     = [trimspace(file(pathexpand("~/.ssh/id_ed25519.pub")))]
    }
  }
}

output "app_ip" {
  value = "10.1.30.16"
}
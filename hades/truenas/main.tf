# TrueNAS SCALE Configuration
# Host: 192.168.1.10 (Hades Proxmox VM)
# Version: TrueNAS SCALE 25.10.1 (Fangtooth)
#
# This Terraform configuration documents the existing TrueNAS setup.
# Pools are created manually via TrueNAS UI (cannot be managed by Terraform).
#
# Storage Layout:
# - primary (10TB) - Main storage pool (sata)
# - secondary (2TB) - Secondary storage pool (sata)  
# - apps (100GB) - Application data pool (local-lvm)
# - usb-ssd (931GB) - USB SanDisk Extreme SSD (NOT connected — pool absent)
# - usb-hdd (931GB) - USB 1TB HDD (NOT connected — pool absent)

locals {
  ssh_pubkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEvVn+sGksOE/YyWYo4meihsZxj3q7KPuzG2Yyfye7+H mb work lap\nssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAed4obmkZLqC59yUxBCkzf8ekVkz/HI1M1WqVKi9+WQ moonblade@luna"

  # Pool information (for reference - pools managed via TrueNAS UI)
  pools = {
    primary = {
      size_tb = 10
      disk    = "sata"
      path    = "/mnt/primary"
    }
    secondary = {
      size_tb = 2
      disk    = "sata"
      path    = "/mnt/secondary"
    }
    apps = {
      size_gb = 100
      disk    = "local-lvm"
      path    = "/mnt/apps"
    }
    usb-ssd = {
      size_gb = 931
      disk    = "usb"
      path    = "/mnt/usb-ssd"
      note    = "SanDisk Extreme SSD via USB passthrough"
    }
    usb-hdd = {
      size_gb = 931
      disk    = "usb"
      path    = "/mnt/usb-hdd"
      note    = "1TB HDD via USB passthrough"
    }
  }
}

# Enable SSH service for remote management
resource "truenas_ssh_config" "ssh" {
  passwordauth = true
}

resource "truenas_service_started" "ssh" {
  service = "ssh"
}

# Root user with SSH key for remote access
# Import with: terraform import truenas_user.root 1
resource "truenas_user" "root" {
  username  = "root"
  full_name = "root"
  uid       = 0
  sshpubkey = local.ssh_pubkey

  lifecycle {
    ignore_changes = [sshpubkey]
  }
}

# moonblade user (uid=1000) — matches Luna's moonblade user.
# Required so NFS games share can mapall to uid=1000, allowing Steam to write
# to game manifests, compatdata, and shadercache.
resource "truenas_user" "moonblade" {
  username  = "moonblade"
  full_name = "moonblade"
  uid       = 1000
}

# zubin user — SMB-only account for Windows access to the zubin share
# uid=3002, smb=true, password set manually via TrueNAS UI or midclt (not manageable via TF provider)
# Created manually: midclt call user.create '{"username":"zubin",...}'
resource "truenas_user" "zubin" {
  username  = "zubin"
  full_name = "Zubin"
  uid       = 3002

  lifecycle {
    # Password and smb flag cannot be set via the TF provider — manage via TrueNAS UI
    ignore_changes = all
  }
}

# zubin dataset permissions: owned by zubin:zubin (uid=3002, gid=3003), mode 0775
resource "truenas_filesystem_setperm" "zubin_perms" {
  path             = "/mnt/primary/root/storage/zubin"
  mode             = "775"
  user             = "zubin"
  group            = "zubin"
  options_stripacl = true

  depends_on = [
    truenas_pool_dataset.primary_root_storage_zubin,
    truenas_user.zubin,
  ]
}

# Fix root folder permissions for NFS and rsync access
resource "truenas_filesystem_setperm" "root_perms" {
  path             = "/mnt/primary/root"
  mode             = "755"
  options_stripacl = true
}

# Fix config folder permissions for NFS access
resource "truenas_filesystem_setperm" "config_perms" {
  path             = "/mnt/primary/root/config"
  mode             = "755"
  options_stripacl = true

  depends_on = [truenas_filesystem_setperm.root_perms]
}

# Games folder: owned by moonblade (uid=1000) so Steam on Luna can write
# manifests, compatdata, and shadercache over NFS.
resource "truenas_filesystem_setperm" "games_perms" {
  path             = "/mnt/primary/root/storage/games"
  mode             = "755"
  user             = "moonblade"
  group            = "moonblade"
  options_stripacl = true
  options_recursive = true

  depends_on = [
    truenas_pool_dataset.primary_root_storage_games,
    truenas_user.moonblade,
  ]
}

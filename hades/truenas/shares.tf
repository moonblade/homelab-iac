resource "truenas_sharing_smb" "root" {
  name      = "root"
  path      = "/mnt/primary/root"
  enabled   = true
  readonly  = false
  browsable = true
}

resource "truenas_sharing_smb" "audiobooks" {
  name      = "audiobooks"
  path      = "/mnt/primary/root/audiobooks"
  enabled   = true
  readonly  = false
  browsable = true
}

resource "truenas_sharing_smb" "downloads" {
  name      = "downloads"
  path      = "/mnt/primary/root/downloads"
  enabled   = true
  readonly  = false
  browsable = true
}

resource "truenas_sharing_smb" "config" {
  name      = "config"
  path      = "/mnt/primary/root/config"
  enabled   = true
  readonly  = false
  browsable = true
}

resource "truenas_sharing_nfs" "primary_root" {
  path         = "/mnt/primary/root"
  comment      = "primaryroot"
  enabled      = true
  ro           = false
  mapall_user  = "moonblade"
  mapall_group = "moonblade"
}

resource "truenas_sharing_nfs" "audiobooks" {
  path         = "/mnt/primary/root/audiobooks"
  enabled      = true
  ro           = false
  mapall_user  = "moonblade"
  mapall_group = "moonblade"
}

resource "truenas_sharing_nfs" "downloads" {
  path         = "/mnt/primary/root/downloads"
  enabled      = true
  ro           = false
  mapall_user  = "moonblade"
  mapall_group = "moonblade"
}

resource "truenas_sharing_nfs" "config" {
  path          = "/mnt/primary/root/config"
  enabled       = true
  ro            = false
  mapall_user   = ""
  mapall_group  = ""
  maproot_user  = "root"
  maproot_group = "root"
}

resource "truenas_sharing_nfs" "config_home_assistant" {
  path          = "/mnt/primary/root/config/home-assistant"
  enabled       = true
  ro            = false
  mapall_user   = ""
  mapall_group  = ""
  maproot_user  = "root"
  maproot_group = "root"

  depends_on = [truenas_pool_dataset.primary_root_config_home_assistant]
}

resource "truenas_sharing_nfs" "storage" {
  path          = "/mnt/primary/root/storage"
  enabled       = true
  ro            = false
  mapall_user   = ""
  mapall_group  = ""
  maproot_user  = "root"
  maproot_group = "root"

  depends_on = [truenas_pool_dataset.primary_root_storage]
}

resource "truenas_sharing_nfs" "storage_kestra" {
  path          = "/mnt/primary/root/storage/kestra"
  enabled       = true
  ro            = false
  mapall_user   = ""
  mapall_group  = ""
  maproot_user  = "root"
  maproot_group = "root"

  depends_on = [truenas_pool_dataset.primary_root_storage_kestra]
}

resource "truenas_sharing_nfs" "storage_authentik" {
  path          = "/mnt/primary/root/storage/authentik"
  enabled       = true
  ro            = false
  mapall_user   = ""
  mapall_group  = ""
  maproot_user  = "root"
  maproot_group = "root"

  depends_on = [truenas_pool_dataset.primary_root_storage_authentik]
}

resource "truenas_sharing_nfs" "storage_ollama" {
  path          = "/mnt/primary/root/storage/ollama"
  enabled       = true
  ro            = false
  mapall_user   = ""
  mapall_group  = ""
  maproot_user  = "root"
  maproot_group = "root"

  depends_on = [truenas_pool_dataset.primary_root_storage_ollama]
}

# Zubin personal storage SMB share — for Windows file copy
resource "truenas_sharing_smb" "storage_zubin" {
  name      = "zubin"
  path      = "/mnt/primary/root/storage/zubin"
  enabled   = true
  readonly  = false
  browsable = true

  depends_on = [truenas_pool_dataset.primary_root_storage_zubin]
}

# Zubin personal storage NFS share.
# mapall to moonblade (uid=1000) so Luna writes land as moonblade.
# Windows NFS clients (Services for NFS) can mount via: \\192.168.1.10\mnt\primary\root\storage\zubin
# or using the NFS path: 192.168.1.10:/mnt/primary/root/storage/zubin
resource "truenas_sharing_nfs" "storage_zubin" {
  path         = "/mnt/primary/root/storage/zubin"
  comment      = "Zubin personal storage"
  enabled      = true
  ro           = false
  mapall_user  = "moonblade"
  mapall_group = "moonblade"

  depends_on = [truenas_pool_dataset.primary_root_storage_zubin]
}

resource "truenas_sharing_nfs" "storage_seafile" {
  path          = "/mnt/primary/root/storage/seafile"
  enabled       = true
  ro            = false
  mapall_user   = ""
  mapall_group  = ""
  maproot_user  = "root"
  maproot_group = "root"

  depends_on = [truenas_pool_dataset.primary_root_storage_seafile]
}

resource "truenas_sharing_nfs" "storage_immich" {
  path          = "/mnt/primary/root/storage/immich"
  enabled       = true
  ro            = false
  mapall_user   = ""
  mapall_group  = ""
  maproot_user  = "root"
  maproot_group = "root"

  depends_on = [truenas_pool_dataset.primary_root_storage_immich]
}

# Games NFS share: mapall to moonblade (uid=1000) so Steam on Luna can write
# game manifests, compatdata, and shadercache without root ownership issues.
resource "truenas_sharing_nfs" "storage_games" {
  path         = "/mnt/primary/root/storage/games"
  enabled      = true
  ro           = false
  mapall_user  = "moonblade"
  mapall_group = "moonblade"

  depends_on = [
    truenas_pool_dataset.primary_root_storage_games,
    truenas_user.moonblade,
  ]
}

resource "truenas_sharing_nfs" "storage_firefly" {
  path          = "/mnt/primary/root/storage/firefly"
  enabled       = true
  ro            = false
  mapall_user   = ""
  mapall_group  = ""
  maproot_user  = "root"
  maproot_group = "root"

  depends_on = [truenas_pool_dataset.primary_root_storage_firefly]
}

# USB pool shares (usb-ssd, usb-hdd) removed — pools no longer connected.
# Reinstate if USB pools are reattached.

# Syncthing data NFS share — mounted into syncthing pod as the sync folder root
resource "truenas_sharing_nfs" "backups_syncthing" {
  path         = "/mnt/primary/root/backups/syncthing"
  comment      = "syncthing sync data"
  enabled      = true
  ro           = false
  mapall_user  = "moonblade"
  mapall_group = "moonblade"

  depends_on = [truenas_pool_dataset.primary_root_backups_syncthing]
}

# Syncthing config NFS share — stores syncthing config/db
resource "truenas_sharing_nfs" "config_syncthing" {
  path         = "/mnt/primary/root/config/syncthing"
  comment      = "syncthing config"
  enabled      = true
  ro           = false
  mapall_user  = "moonblade"
  mapall_group = "moonblade"

  depends_on = [truenas_pool_dataset.primary_root_config_syncthing]
}

# storage-backed: critical small k8s PVCs, replicated to secondary like config
resource "truenas_sharing_nfs" "storage_backed" {
  path          = "/mnt/primary/root/storage-backed"
  enabled       = true
  ro            = false
  mapall_user   = ""
  mapall_group  = ""
  maproot_user  = "root"
  maproot_group = "root"

  depends_on = [truenas_pool_dataset.primary_root_storage_backed]
}

# Kopia backup SMB share — for direct Windows/macOS SMB client access if needed
resource "truenas_sharing_smb" "backups_kopia" {
  name      = "kopia"
  path      = "/mnt/primary/root/backups/kopia"
  enabled   = true
  readonly  = false
  browsable = false

  depends_on = [truenas_pool_dataset.primary_root_backups_kopia]
}

# Kopia backup NFS share — used by kopia server pod on k8s (consistent with other NFS mounts)
# mapall to moonblade (uid=1000) so kopia server pod (runAsUser=1000) can read/write
resource "truenas_sharing_nfs" "backups_kopia" {
  path         = "/mnt/primary/root/backups/kopia"
  comment      = "kopia backup repository"
  enabled      = true
  ro           = false
  mapall_user  = "moonblade"
  mapall_group = "moonblade"

  depends_on = [truenas_pool_dataset.primary_root_backups_kopia]
}



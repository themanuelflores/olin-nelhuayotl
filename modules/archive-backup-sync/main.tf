locals {
  endpoints = {
    urbackup_web_url = "http://${var.archive_host}:55414"
    syncthing_ui_url = "http://${var.archive_host}:8384"
  }

  zfs_dataset_bindings = {
    pool                   = var.zfs_pool
    urbackup_zfs_files     = var.urbackup_zfs_files
    urbackup_zfs_images    = var.urbackup_zfs_images
    urbackup_database_path = var.urbackup_database_path
    urbackup_backups_path  = var.urbackup_backups_path
    syncthing_archive_path = var.syncthing_archive_path
    syncthing_backups_path = var.syncthing_backups_path
  }

  urbackup_service = var.enable_urbackup ? {
    urbackup-zfs = {
      image          = "uroni/urbackup-server:latest-zfs"
      container_name = "urbackup"
      privileged     = true
      cap_add        = ["SYS_ADMIN"]
      restart        = "unless-stopped"
      environment = {
        PUID      = var.urbackup_puid
        GUID      = var.urbackup_guid
        ZFS_FILES = var.urbackup_zfs_files
        ZFS_IMAGE = var.urbackup_zfs_images
        TZ        = var.timezone
      }
      volumes = [
        "${var.urbackup_database_path}:/var/urbackup",
        "${var.urbackup_backups_path}:/backups",
      ]
      devices = ["/dev/zfs:/dev/zfs"]
      ports = [
        "55413:55413/tcp",
        "55414:55414/tcp",
        "55415:55415/tcp",
        "35623:35623/udp",
      ]
    }
  } : {}

  syncthing_service = var.enable_syncthing ? {
    syncthing = {
      image          = "syncthing/syncthing:latest"
      container_name = "syncthing_archive"
      restart        = "unless-stopped"
      network_mode   = "host"
      volumes = [
        "${var.syncthing_archive_path}:/var/syncthing/archive",
        "${var.syncthing_backups_path}:/var/syncthing/backups",
      ]
    }
  } : {}

  compose_spec = {
    services = merge(local.urbackup_service, local.syncthing_service)
  }
}

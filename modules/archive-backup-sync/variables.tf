variable "archive_host" {
  description = "LAN hostname or IP of the TrueNAS SCALE archive node (Olin Caxitl)."
  type        = string
  default     = "olin-caxitl.lan"
}

variable "zfs_pool" {
  description = "Root ZFS pool name on TrueNAS SCALE."
  type        = string
  default     = "tank"
}

variable "urbackup_zfs_files" {
  description = "ZFS dataset path (without leading slash or /mnt) for UrBackup file snapshots."
  type        = string
  default     = "tank/persistent/urbackup/files"
}

variable "urbackup_zfs_images" {
  description = "ZFS dataset path (without leading slash or /mnt) for UrBackup image snapshots."
  type        = string
  default     = "tank/persistent/urbackup/images"
}

variable "urbackup_database_path" {
  description = "Host path for UrBackup SQLite/config database."
  type        = string
  default     = "/mnt/tank/persistent/app_data/urbackup"
}

variable "urbackup_backups_path" {
  description = "Host mount root for UrBackup backups."
  type        = string
  default     = "/mnt/tank/persistent/urbackup"
}

variable "urbackup_puid" {
  description = "POSIX UID for UrBackup service."
  type        = number
  default     = 1000
}

variable "urbackup_guid" {
  description = "POSIX GID for UrBackup service (e.g. TrueNAS builtin_administrators)."
  type        = number
  default     = 544
}

variable "syncthing_archive_path" {
  description = "Host ZFS path synced as the archive folder in Syncthing."
  type        = string
  default     = "/mnt/tank/persistent/media"
}

variable "syncthing_backups_path" {
  description = "Host ZFS path synced as the backups folder in Syncthing."
  type        = string
  default     = "/mnt/tank/persistent/docs"
}

variable "timezone" {
  description = "IANA timezone for backup schedules."
  type        = string
  default     = "UTC"
}

variable "enable_urbackup" {
  description = "Include uroni/urbackup-server:latest-zfs service."
  type        = bool
  default     = true
}

variable "enable_syncthing" {
  description = "Include Syncthing mesh sync service."
  type        = bool
  default     = true
}

include "root" {
  path = find_in_parent_folders()
}

terraform {
  # In production, pin a Git release tag:
  # source = "git::https://github.com/<your-user>/olin-nelhuayotl.git//modules/truenas-storage?ref=v0.1.0"
  source = "../../../../modules/truenas-storage"
}

inputs = {
  node_name            = "olin-caxitl"
  hostname             = "olin-caxitl.lan"
  zfs_pool             = "tank"
  manage_minio_buckets = true
}

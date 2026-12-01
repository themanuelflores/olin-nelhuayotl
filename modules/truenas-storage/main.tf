locals {
  pool_root = "/mnt/${var.zfs_pool}"

  # Canonical 3-tier ZFS dataset layout on Olin Caxitl (TrueNAS SCALE)
  zfs_tiers = {
    persistent = {
      root            = "${local.pool_root}/persistent"
      app_data        = "${local.pool_root}/persistent/app_data"
      homelab         = "${local.pool_root}/persistent/homelab"
      op_binary       = "${local.pool_root}/persistent/homelab/bin/op"
      dockhand_data   = "${local.pool_root}/persistent/homelab/dockhand/data"
      dockhand_stacks = "${local.pool_root}/persistent/homelab/dockhand/stacks"
      docs            = "${local.pool_root}/persistent/docs"
      db_postgres_16k = "${local.pool_root}/persistent/db_postgres_16k"
      db_influx_64k   = "${local.pool_root}/persistent/db_influx_64k"
      logs_archive    = "${local.pool_root}/persistent/logs_archive"
      media           = "${local.pool_root}/persistent/media"
    }
    reproducible = {
      root                 = "${local.pool_root}/reproducible"
      sim_ocean_veros      = "${local.pool_root}/reproducible/sim_ocean_veros"
      models_llm           = "${local.pool_root}/reproducible/models_llm"
      dataset_common_crawl = "${local.pool_root}/reproducible/dataset_common_crawl"
    }
    volatile = {
      root                = "${local.pool_root}/volatile"
      scratch_render      = "${local.pool_root}/volatile/scratch_render"
      tmp_downloads       = "${local.pool_root}/volatile/tmp_downloads"
      test_sandbox_python = "${local.pool_root}/volatile/test_sandbox_python"
    }
  }

  minio_endpoint = "${var.minio_scheme}://${var.hostname}:${var.minio_port}"
}

resource "minio_s3_bucket" "core" {
  for_each = var.manage_minio_buckets ? var.s3_buckets : {}

  bucket = each.key
  acl    = each.value.acl
}

resource "minio_s3_bucket_versioning" "core" {
  for_each = var.manage_minio_buckets ? {
    for name, cfg in var.s3_buckets : name => cfg if cfg.versioning
  } : {}

  bucket = minio_s3_bucket.core[each.key].bucket

  versioning_configuration {
    status = "Enabled"
  }
}

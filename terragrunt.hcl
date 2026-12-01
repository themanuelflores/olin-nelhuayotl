# ==============================================================================
# Olin Nelhuayotl - Root Terragrunt Configuration Template
# ==============================================================================
# Enforces OpenTofu (MPL 2.0) and stores isolated per-node / per-service state
# locally in an S3-compatible MinIO bucket hosted on the Archive Node
# (Olin Caxitl / TrueNAS SCALE).
#
# In your private control repository (e.g. olin-live), include this file or
# copy it as your root terragrunt.hcl and supply credentials via environment
# variables (resolved through 1Password CLI: `op run -- terragrunt ...`).
# ==============================================================================

locals {
  archive_host     = get_env("OLIN_ARCHIVE_HOST", "olin-caxitl.lan")
  minio_port       = get_env("OLIN_MINIO_PORT", "9000")
  minio_scheme     = get_env("OLIN_MINIO_SCHEME", "http")
  state_bucket     = get_env("OLIN_STATE_BUCKET", "olin-terraform-state")
  state_region     = get_env("OLIN_STATE_REGION", "us-east-1")
  environment_name = get_env("OLIN_ENV", "homelab")
}

# Enforce OpenTofu (100% open-source MPL 2.0)
terraform_binary = "tofu"

# Isolated remote state per leaf directory, stored locally on TrueNAS MinIO S3
remote_state {
  backend = "s3"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
  config = {
    bucket = local.state_bucket
    key    = "${local.environment_name}/${path_relative_to_include()}/tofu.tfstate"
    region = local.state_region

    endpoints = {
      s3 = "${local.minio_scheme}://${local.archive_host}:${local.minio_port}"
    }

    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    use_path_style              = true
  }
}

# Global default inputs inherited by all child Terragrunt modules
inputs = {
  environment = local.environment_name
  cluster     = "olin-nelhuayotl"
}

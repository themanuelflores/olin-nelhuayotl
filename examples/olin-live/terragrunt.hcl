# ==============================================================================
# Example Private Control Repo Root terragrunt.hcl
# ==============================================================================

locals {
  archive_host = get_env("OLIN_ARCHIVE_HOST", "olin-caxitl.lan")
  state_bucket = get_env("OLIN_STATE_BUCKET", "olin-terraform-state")
}

terraform_binary = "tofu"

remote_state {
  backend = "s3"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
  config = {
    bucket = local.state_bucket
    key    = "homelab/${path_relative_to_include()}/tofu.tfstate"
    region = "us-east-1"

    endpoints = {
      s3 = "http://${local.archive_host}:9000"
    }

    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    use_path_style              = true
  }
}

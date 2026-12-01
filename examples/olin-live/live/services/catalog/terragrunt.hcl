include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../../modules/services"
}

dependency "archive" {
  config_path = "../../nodes/olin-caxitl"
}

inputs = {
  domain_suffix = "olin.lan"
  zfs_tiers     = dependency.archive.outputs.zfs_tiers

  enabled_services = {
    pihole          = true
    nginx_proxy_mgr = true
    multiwikiserver = true
    searxng         = true
    jupyterlab      = true
    ollama_gateway  = true
    rgb_lights      = true
    forgejo_git_lfs = false # Toggle true when ready for local Git LFS studio assets
    uptime_kuma     = true
  }
}

include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../../modules/k8s-core-addons"
}

dependency "control_plane" {
  config_path = "../../nodes/olin-yacantli"
}

inputs = {
  enable_external_secrets     = true
  onepassword_connect_host    = dependency.control_plane.outputs.onepassword_connect_url
  onepassword_connect_token   = get_env("OP_CONNECT_TOKEN", "")
  enable_nvidia_device_plugin = true
}

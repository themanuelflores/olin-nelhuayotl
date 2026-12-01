include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../../modules/wsl-compute-node"
}

dependency "control_plane" {
  config_path = "../olin-yacantli"
}

dependency "archive" {
  config_path = "../olin-caxitl"
}

inputs = {
  node_name               = "olin-tlanextli"
  hostname                = "olin-tlanextli.lan"
  control_plane_endpoints = dependency.control_plane.outputs.endpoints
  minio_endpoint          = dependency.archive.outputs.minio_endpoint
  gpu_model               = "rtx-4080"
  vram_gb                 = 16
  llm_capable             = true
  preemptible             = true
  orchestrator            = "compose"
}

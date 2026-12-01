include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../../modules/linux-compute-node"
}

dependency "control_plane" {
  config_path = "../olin-yacantli"
}

dependency "archive" {
  config_path = "../olin-caxitl"
}

inputs = {
  node_name               = "olin-chicahualiztli"
  hostname                = "olin-chicahualiztli.lan"
  control_plane_endpoints = dependency.control_plane.outputs.endpoints
  archive_hostname        = dependency.archive.outputs.hostname
  minio_endpoint          = dependency.archive.outputs.minio_endpoint
  gpu_model               = "gtx-1080ti"
  vram_gb                 = 11
  llm_capable             = false
  orchestrator            = "compose"
}

include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../../modules/rpi5-control-plane"
}

inputs = {
  node_name     = "olin-yacantli"
  hostname      = "olin-yacantli.lan"
  domain_suffix = "olin.lan"
  orchestrator  = "compose" # Switch to "k3s" when migrating control plane to Kubernetes
}

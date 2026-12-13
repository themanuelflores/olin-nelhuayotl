locals {
  catalog = {
    pihole = {
      enabled      = var.enabled_services.pihole
      layer        = "ingress"
      target_role  = "control-plane"
      hostname     = "${lookup(var.subdomain_overrides, "pihole", "dns")}.${var.domain_suffix}"
      storage_path = "${var.zfs_tiers.persistent.app_data}/pihole"
      rbac_policy  = "policy-platform-admin"
    }
    nginx_proxy_mgr = {
      enabled      = var.enabled_services.nginx_proxy_mgr
      layer        = "ingress"
      target_role  = "control-plane"
      hostname     = "${lookup(var.subdomain_overrides, "nginx_proxy_mgr", "proxy")}.${var.domain_suffix}"
      storage_path = "${var.zfs_tiers.persistent.app_data}/npm"
      rbac_policy  = "policy-platform-admin"
    }
    multiwikiserver = {
      enabled      = var.enabled_services.multiwikiserver
      layer        = "knowledge"
      target_role  = "control-plane"
      hostname     = "${lookup(var.subdomain_overrides, "multiwikiserver", "wiki")}.${var.domain_suffix}"
      storage_path = "${var.zfs_tiers.persistent.docs}/mws"
      rbac_policy  = "policy-knowledge-read"
    }
    searxng = {
      enabled      = var.enabled_services.searxng
      layer        = "knowledge"
      target_role  = "compute-standard"
      hostname     = "${lookup(var.subdomain_overrides, "searxng", "search")}.${var.domain_suffix}"
      storage_path = "${var.zfs_tiers.persistent.app_data}/searxng"
      rbac_policy  = "policy-knowledge-read"
    }
    jupyterlab = {
      enabled      = var.enabled_services.jupyterlab
      layer        = "knowledge"
      target_role  = "compute-standard"
      hostname     = "${lookup(var.subdomain_overrides, "jupyterlab", "jupyter")}.${var.domain_suffix}"
      storage_path = var.zfs_tiers.reproducible.sim_ocean_veros
      rbac_policy  = "policy-platform-admin"
    }
    ollama_gateway = {
      enabled      = var.enabled_services.ollama_gateway
      layer        = "ai-gateway"
      target_role  = "compute-accelerator"
      hostname     = "${lookup(var.subdomain_overrides, "ollama_gateway", "ollama")}.${var.domain_suffix}"
      storage_path = var.zfs_tiers.reproducible.models_llm
      rbac_policy  = "policy-llm-standard"
    }
    rgb_lights = {
      enabled      = var.enabled_services.rgb_lights
      layer        = "hardware"
      target_role  = "compute-accelerator"
      hostname     = "${lookup(var.subdomain_overrides, "rgb_lights", "lights")}.${var.domain_suffix}"
      storage_path = ""
      rbac_policy  = "policy-ambient-hardware-control"
    }
    forgejo_git_lfs = {
      enabled      = var.enabled_services.forgejo_git_lfs
      layer        = "studio"
      target_role  = "storage-archive"
      hostname     = "${lookup(var.subdomain_overrides, "forgejo_git_lfs", "git")}.${var.domain_suffix}"
      storage_path = "${var.zfs_tiers.persistent.app_data}/forgejo"
      rbac_policy  = "policy-archive-storage-rw"
    }
    uptime_kuma = {
      enabled      = var.enabled_services.uptime_kuma
      layer        = "studio"
      target_role  = "control-plane"
      hostname     = "${lookup(var.subdomain_overrides, "uptime_kuma", "status")}.${var.domain_suffix}"
      storage_path = "${var.zfs_tiers.persistent.app_data}/uptime-kuma"
      rbac_policy  = "policy-grafana-view"
    }
  }

  active_services = {
    for name, svc in local.catalog : name => svc if svc.enabled
  }
}

variable "domain_suffix" {
  description = "Internal DNS domain suffix (e.g. olin.lan)."
  type        = string
  default     = "olin.lan"
}

variable "zfs_tiers" {
  description = "3-tier ZFS paths map output from modules/truenas-storage."
  type = object({
    persistent   = map(string)
    reproducible = map(string)
    volatile     = map(string)
  })
}

variable "enabled_services" {
  description = "Feature toggles for optional Hobbyist & Indie Studio services."
  type = object({
    pihole          = optional(bool, true)
    nginx_proxy_mgr = optional(bool, true)
    multiwikiserver = optional(bool, true)
    searxng         = optional(bool, true)
    jupyterlab      = optional(bool, true)
    ollama_gateway  = optional(bool, true)
    rgb_lights      = optional(bool, false)
    forgejo_git_lfs = optional(bool, false)
    uptime_kuma     = optional(bool, true)
  })
  default = {}
}

variable "subdomain_overrides" {
  description = "Optional map of service keys (e.g. 'multiwikiserver', 'ollama_gateway', 'rgb_lights') to custom subdomain labels overriding default FQDN prefixes."
  type        = map(string)
  default     = {}
}

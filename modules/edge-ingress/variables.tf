variable "control_plane_host" {
  description = "LAN hostname or IP of the ingress/DNS host (Olin Yacantli)."
  type        = string
  default     = "olin-yacantli.lan"
}

variable "control_plane_ip" {
  description = "Static LAN IP address returned by split-horizon local DNS records for proxied services (RFC 5737 placeholder default)."
  type        = string
  default     = "192.0.2.10"
}

variable "domain_suffix" {
  description = "Internal or homelab DNS suffix (e.g. olin.lan)."
  type        = string
  default     = "olin.lan"
}

variable "data_root" {
  description = "Persistent host directory for Pi-hole and Nginx Proxy Manager state."
  type        = string
  default     = "/srv/olin/edge-ingress"
}

variable "timezone" {
  description = "IANA timezone for Pi-hole and reverse proxy containers."
  type        = string
  default     = "UTC"
}

variable "upstream_dns" {
  description = "Upstream DNS resolvers used by Pi-hole."
  type        = list(string)
  default     = ["1.1.1.1", "9.9.9.9"]
}

variable "pihole_web_port" {
  description = "Host HTTP port exposing the Pi-hole admin UI (avoids port 80 conflict with NPM)."
  type        = number
  default     = 9080
}

variable "npm_admin_port" {
  description = "Host port exposing the Nginx Proxy Manager admin UI."
  type        = number
  default     = 81
}

variable "npm_image" {
  description = "Nginx Proxy Manager container image."
  type        = string
  default     = "jc21/nginx-proxy-manager:latest"
}

variable "enable_pihole_exporter" {
  description = "Include pihole-exporter Prometheus sidecar."
  type        = bool
  default     = true
}

variable "service_dns_records" {
  description = "Optional map of service names to FQDNs (consumes modules/services internal_dns_records output directly)."
  type        = map(string)
  default     = {}
}

variable "network_name" {
  description = "Docker bridge network shared with control plane services."
  type        = string
  default     = "olin-control-net"
}

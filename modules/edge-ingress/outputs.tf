output "endpoints" {
  description = "Split-horizon DNS, Nginx Proxy Manager admin, and Pi-hole metrics endpoints."
  value       = local.endpoints
}

output "dnsmasq_custom_list" {
  description = "Pi-hole /etc/pihole/custom.list lines generated from service_dns_records."
  value       = local.dnsmasq_custom_list
}

output "compose_yaml" {
  description = "Rendered Docker Compose YAML for Pi-hole, Nginx Proxy Manager, and optional pihole-exporter."
  value       = yamlencode(local.compose_spec)
}

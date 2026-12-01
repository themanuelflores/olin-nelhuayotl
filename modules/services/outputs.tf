output "active_services" {
  description = "Enabled hobbyist and studio services with target roles, DNS hostnames, ZFS storage bindings, and RBAC policies."
  value       = local.active_services
}

output "internal_dns_records" {
  description = "Map of service names to internal FQDNs for Pi-hole / Nginx Proxy Manager provisioning."
  value = {
    for name, svc in local.active_services : name => svc.hostname
  }
}

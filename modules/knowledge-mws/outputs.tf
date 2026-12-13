output "endpoints" {
  description = "Canonical MultiWikiServer, MCP Server, and Weaviate endpoints."
  value       = local.endpoints
}

output "rbac_policies" {
  description = "Olin Nelhuayotl core Authentik RBAC policies governing knowledge read/write access."
  value       = local.rbac_policies
}

output "compose_yaml" {
  description = "Rendered Docker Compose YAML for MultiWikiServer, MWS MCP Server, and Weaviate."
  value       = yamlencode(local.compose_spec)
}

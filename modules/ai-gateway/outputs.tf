output "endpoints" {
  description = "Canonical OIDC LLM gateway, Ollama, and SearXNG endpoints."
  value       = local.endpoints
}

output "rbac_policies" {
  description = "Olin Nelhuayotl Authentik policies enforced by the AI gateway."
  value       = local.rbac_policies
}

output "searxng_template_path" {
  description = "Path to the sanitized SearXNG settings template."
  value       = "${path.module}/templates/searxng-settings.yml"
}

output "compose_yaml" {
  description = "Rendered Docker Compose YAML for RTX-gated Ollama, OIDC AI Gateway, and optional SearXNG."
  value       = yamlencode(local.compose_spec)
}

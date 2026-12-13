output "endpoints" {
  description = "Ambient RGB controller UI, webhook API, and Authentik OIDC issuer endpoints."
  value       = local.endpoints
}

output "webhook_contract" {
  description = "Webhook endpoint and cluster state-to-lighting profile contract for Celery/agent signals."
  value       = local.webhook_contract
}

output "rbac_policies" {
  description = "Authentik RBAC policies governing ambient hardware lighting control."
  value       = local.rbac_policies
}

output "compose_yaml" {
  description = "Rendered Docker Compose YAML for the ambient telemetry RGB webhook controller."
  value       = yamlencode(local.compose_spec)
}

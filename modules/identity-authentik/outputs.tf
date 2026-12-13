output "endpoints" {
  description = "Canonical Authentik identity, OIDC issuer, PostgreSQL, and Redis endpoints."
  value       = local.endpoints
}

output "blueprint_mounts" {
  description = "Read-only layered Authentik blueprint mounts (public core + private workloads)."
  value       = local.blueprint_mounts
}

output "env_contract" {
  description = "Environment variables passed to Authentik containers for blueprint interpolation."
  value       = local.authentik_common_env
}

output "compose_yaml" {
  description = "Rendered Docker Compose YAML for Authentik server, worker, PostgreSQL, and Redis."
  value       = yamlencode(local.compose_spec)
}

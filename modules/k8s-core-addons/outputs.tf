output "cluster_secret_store_name" {
  description = "Name of the ESO ClusterSecretStore connected to 1Password Connect."
  value       = var.enable_external_secrets ? "onepassword-connect" : null
}

output "eso_namespace" {
  description = "Kubernetes namespace hosting External Secrets Operator."
  value       = var.enable_external_secrets ? var.eso_namespace : null
}

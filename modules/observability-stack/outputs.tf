output "endpoints" {
  description = "Canonical observability ingestion and UI endpoints."
  value       = local.endpoints
}

output "scrape_labels" {
  description = "Docker container labels required for automatic Alloy Prometheus scraping."
  value       = local.scrape_labels
}

output "template_paths" {
  description = "Paths to bundled sanitized observability templates relative to this module."
  value = {
    alloy_config       = "${path.module}/templates/alloy-config.river"
    grafana_ini        = "${path.module}/templates/grafana.ini"
    grafana_datasource = "${path.module}/templates/grafana-datasources.yml"
    grafana_dashboards = "${path.module}/templates/grafana-dashboards.yml"
    loki_config        = "${path.module}/templates/loki-config.yml"
    tempo_config       = "${path.module}/templates/tempo.yaml"
    celery_dashboard   = "${path.module}/templates/dashboards/celery_telemetry.json"
  }
}

output "compose_yaml" {
  description = "Rendered Docker Compose YAML for the PLG + Tempo + Alloy observability stack."
  value       = yamlencode(local.compose_spec)
}

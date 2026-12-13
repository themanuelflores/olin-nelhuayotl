# Module: `observability-stack`

Turnkey **PLG + Tempo + Grafana Alloy** observability module supporting ARM64 and AMD64 nodes, with pre-configured `trace_id` log-to-trace correlation, MinIO S3 Loki chunk storage, Redis/Pi-hole/NVIDIA GPU exporters, and a bundled Celery telemetry Grafana dashboard (`templates/dashboards/celery_telemetry.json`).

## Included Sanitized Templates (`templates/`)

- `alloy-config.river` — Docker socket log collector + dynamic `prometheus.io/scrape=true` metrics scraper
- `grafana.ini` — Authentik Generic OIDC integration (env-parameterized)
- `grafana-datasources.yml` — Prometheus, Loki (with Tempo `trace_id` derived field), and Tempo (with Loki search & node graph)
- `grafana-dashboards.yml` + `dashboards/celery_telemetry.json`
- `loki-config.yml` — S3 TSDB v13 backed by MinIO on `Olin Caxitl`
- `tempo.yaml` — OTLP gRPC (`:4317`) and HTTP (`:4318`) trace receiver

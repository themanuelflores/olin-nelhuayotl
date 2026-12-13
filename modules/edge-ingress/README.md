# Module: `edge-ingress`

Split-horizon local DNS (**Pi-hole**) + SSL reverse proxy (**Nginx Proxy Manager**) + **Pi-hole Prometheus Exporter** module designed to consume `modules/services`'s `internal_dns_records` output directly.

## Features

- Keeps Pi-hole admin UI on port `9080` so Nginx Proxy Manager owns ports `80` and `443`.
- Generates a ready-to-import `dnsmasq_custom_list` from `service_dns_records` (including custom `subdomain_overrides`).
- Exposes `pihole-exporter` metrics for Grafana Alloy scraping.

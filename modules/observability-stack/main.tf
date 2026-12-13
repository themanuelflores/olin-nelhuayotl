locals {
  endpoints = {
    prometheus_url              = "http://${var.control_plane_host}:9090"
    prometheus_remote_write_url = "http://${var.control_plane_host}:9090/api/v1/write"
    loki_push_url               = "http://${var.control_plane_host}:3100/loki/api/v1/push"
    tempo_url                   = "http://${var.control_plane_host}:3200"
    tempo_otlp_grpc_endpoint    = "http://${var.control_plane_host}:4317"
    tempo_otlp_http_endpoint    = "http://${var.control_plane_host}:4318"
    grafana_url                 = "https://grafana.${var.domain_suffix}"
    grafana_local_url           = "http://${var.control_plane_host}:3000"
  }

  scrape_labels = {
    "prometheus.io/scrape" = "true"
    "prometheus.io/port"   = "8000"
  }

  base_services = {
    prometheus = {
      image          = "prom/prometheus:latest"
      container_name = "prometheus"
      restart        = "unless-stopped"
      ports          = ["9090:9090"]
      command = [
        "--config.file=/etc/prometheus/prometheus.yml",
        "--web.enable-remote-write-receiver",
        "--storage.tsdb.path=/prometheus",
        "--storage.tsdb.retention.time=${var.prometheus_retention}",
      ]
      volumes  = ["${var.data_root}/prometheus:/prometheus"]
      networks = [var.network_name]
    }
    loki = {
      image          = "grafana/loki:3.1.1"
      container_name = "loki"
      restart        = "unless-stopped"
      ports          = ["3100:3100"]
      command        = "-config.file=/etc/loki/local-config.yaml -config.expand-env=true"
      environment = {
        MINIO_ROOT_USER     = "$${MINIO_ROOT_USER}"
        MINIO_ROOT_PASSWORD = "$${MINIO_ROOT_PASSWORD}"
        OLIN_ARCHIVE_HOST   = var.archive_host
        LOKI_S3_BUCKET      = var.loki_bucket
      }
      volumes  = ["${var.config_root}/loki-config.yml:/etc/loki/local-config.yaml:ro"]
      networks = [var.network_name]
    }
    tempo = {
      image          = "grafana/tempo:2.6.1"
      container_name = "tempo"
      restart        = "unless-stopped"
      ports          = ["3200:3200", "4317:4317", "4318:4318"]
      command        = ["-config.file=/etc/tempo.yaml"]
      volumes = [
        "${var.config_root}/tempo.yaml:/etc/tempo.yaml:ro",
        "${var.data_root}/tempo:/var/tempo",
      ]
      networks = [var.network_name]
    }
    grafana = {
      image          = "grafana/grafana:11.3.0"
      container_name = "grafana"
      restart        = "unless-stopped"
      ports          = ["3000:3000"]
      environment = {
        GF_SECURITY_ADMIN_PASSWORD = "$${GRAFANA_ADMIN_PASSWORD}"
        GF_AUTH_CLIENT_ID          = "$${GRAFANA_AUTH_CLIENT_ID}"
        GF_AUTH_CLIENT_SECRET      = "$${GRAFANA_AUTH_CLIENT_SECRET}"
        GF_SERVER_DOMAIN           = "grafana.${var.domain_suffix}"
        AUTH_DOMAIN_ROOT           = "auth.${var.domain_suffix}"
      }
      volumes = [
        "${var.config_root}/grafana.ini:/etc/grafana/grafana.ini:ro",
        "${var.config_root}/grafana-datasources.yml:/etc/grafana/provisioning/datasources/datasources.yml:ro",
        "${var.config_root}/grafana-dashboards.yml:/etc/grafana/provisioning/dashboards/dashboards.yml:ro",
        "${var.config_root}/dashboards:/etc/grafana/provisioning/dashboards/json:ro",
      ]
      networks = [var.network_name]
    }
    alloy = {
      image          = "grafana/alloy:latest"
      container_name = "alloy_${var.arch}"
      restart        = "unless-stopped"
      command        = "run --server.http.listen-addr=0.0.0.0:12345 /etc/alloy/config.river"
      volumes = [
        "/var/run/docker.sock:/var/run/docker.sock:ro",
        "${var.config_root}/alloy-config.river:/etc/alloy/config.river:ro",
      ]
      environment = {
        TZ             = var.timezone
        LOKI_URL       = "http://loki:3100/loki/api/v1/push"
        PROMETHEUS_URL = "http://prometheus:9090/api/v1/write"
        NODE_NAME      = var.control_plane_host
      }
      networks = [var.network_name]
    }
  }

  optional_pihole_exporter = var.enable_pihole_exporter ? {
    pihole-exporter = {
      image          = "alantoch/pihole-exporter:6.0"
      container_name = "pihole_exporter"
      restart        = "unless-stopped"
      environment = {
        PIHOLE_BASE_URL     = "http://pihole:80"
        PIHOLE_APP_PASSWORD = "$${PIHOLE_PASSWORD}"
      }
      networks = [var.network_name]
    }
  } : {}

  optional_redis_exporter = var.enable_redis_exporter ? {
    redis-exporter = {
      image          = "oliver006/redis_exporter:v1.67.0"
      container_name = "redis_exporter"
      restart        = "unless-stopped"
      ports          = ["9121:9121"]
      environment    = { REDIS_ADDR = "redis://redis:6379" }
      networks       = [var.network_name]
    }
  } : {}

  optional_gpu_exporter = var.enable_gpu_exporter ? {
    gpu-exporter = {
      image          = "utkuozdemir/nvidia_gpu_exporter:1.15.1"
      container_name = "nvidia_gpu_exporter"
      restart        = "unless-stopped"
      ports          = ["9400:9400"]
      labels = {
        "prometheus.io/scrape" = "true"
        "prometheus.io/port"   = "9400"
      }
    }
  } : {}

  compose_spec = {
    networks = {
      (var.network_name) = { external = true }
    }
    services = merge(
      local.base_services,
      local.optional_pihole_exporter,
      local.optional_redis_exporter,
      local.optional_gpu_exporter,
    )
  }
}

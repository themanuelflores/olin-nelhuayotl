locals {
  endpoints = {
    dns_server         = var.control_plane_ip
    pihole_admin_url   = "http://${var.control_plane_host}:${var.pihole_web_port}/admin"
    npm_admin_url      = "http://${var.control_plane_host}:${var.npm_admin_port}"
    pihole_metrics_url = "http://${var.control_plane_host}:9617/metrics"
  }

  # Render Pi-hole custom.list entries from modules/services internal_dns_records
  dnsmasq_custom_list = join("\n", [
    for svc in sort(keys(var.service_dns_records)) :
    "${var.control_plane_ip} ${var.service_dns_records[svc]}"
  ])

  base_services = {
    pihole = {
      image          = "pihole/pihole:latest"
      container_name = "pihole"
      restart        = "unless-stopped"
      dns            = var.upstream_dns
      ports = [
        "53:53/tcp",
        "53:53/udp",
        "${var.pihole_web_port}:80",
      ]
      environment = {
        TZ                = var.timezone
        WEBPASSWORD       = "$${PIHOLE_PASSWORD}"
        DNSMASQ_LISTENING = "all"
      }
      volumes = [
        "${var.data_root}/pihole/etc-pihole:/etc/pihole",
        "${var.data_root}/pihole/etc-dnsmasq.d:/etc/dnsmasq.d",
      ]
      networks = [var.network_name]
    }
    proxy-manager = {
      image          = var.npm_image
      container_name = "proxy_manager"
      restart        = "unless-stopped"
      depends_on     = ["pihole"]
      ports = [
        "80:80",
        "${var.npm_admin_port}:81",
        "443:443",
      ]
      volumes = [
        "${var.data_root}/npm/data:/data",
        "${var.data_root}/npm/letsencrypt:/etc/letsencrypt",
      ]
      networks = [var.network_name]
    }
  }

  optional_exporter = var.enable_pihole_exporter ? {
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

  compose_spec = {
    networks = {
      (var.network_name) = {
        name   = var.network_name
        driver = "bridge"
      }
    }
    services = merge(local.base_services, local.optional_exporter)
  }
}

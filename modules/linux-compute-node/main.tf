locals {
  node_labels = {
    "node.olin.network/role"    = "compute-standard"
    "gpu.nvidia.com/model"      = var.gpu_model
    "gpu.nvidia.com/vram"       = "${var.vram_gb}gb"
    "olin.network/llm-capable"  = tostring(var.llm_capable)
    "olin.network/preemptible"  = "false"
    "olin.network/platform"     = "ubuntu-linux"
    "olin.network/orchestrator" = var.orchestrator
  }

  capability_queues = [
    "queue:accelerator-standard",
    "queue:cpu-batch",
  ]

  nfs_mounts = {
    reproducible = {
      source = "${var.archive_hostname}:/mnt/tank/reproducible"
      target = "/mnt/olin/reproducible"
      opts   = "nfs4,_netdev,auto,nofail,timeo=14,intr"
    }
  }

  worker_env_contract = {
    NODE_NAME                   = var.node_name
    OLIN_ORCHESTRATOR           = var.orchestrator
    CELERY_BROKER_URL           = lookup(var.control_plane_endpoints, "redis_broker_url", "")
    CELERY_RESULT_BACKEND       = lookup(var.control_plane_endpoints, "redis_result_backend", "")
    OTEL_EXPORTER_OTLP_ENDPOINT = lookup(var.control_plane_endpoints, "otlp_grpc_endpoint", "")
    S3_ENDPOINT_URL             = var.minio_endpoint
    CELERY_QUEUES               = join(",", local.capability_queues)
    CELERY_TASK_ACKS_LATE       = "true"
    CELERY_REJECT_ON_LOST       = "true"
    CELERY_PREFETCH_MULTIPLIER  = "1"
  }
}

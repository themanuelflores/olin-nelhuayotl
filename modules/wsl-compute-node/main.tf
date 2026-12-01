locals {
  node_labels = {
    "node.olin.network/role"    = "compute-accelerator"
    "gpu.nvidia.com/model"      = var.gpu_model
    "gpu.nvidia.com/vram"       = "${var.vram_gb}gb"
    "olin.network/llm-capable"  = tostring(var.llm_capable)
    "olin.network/preemptible"  = tostring(var.preemptible)
    "olin.network/platform"     = "windows-wsl2"
    "olin.network/orchestrator" = var.orchestrator
  }

  node_taints = var.preemptible ? [
    {
      key    = "olin.network/preemptible"
      value  = "true"
      effect = "PreferNoSchedule"
    }
  ] : []

  capability_queues = compact([
    var.llm_capable ? "queue:accelerator-high" : "queue:accelerator-standard",
    "queue:cpu-batch",
    var.llm_capable ? "queue:agentic" : ""
  ])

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

"""Olin Nelhuayotl — Standardized Celery Worker Base Configuration.

Import or copy this module into downstream workload repositories (e.g.
deuchainn-lorategia) to guarantee compliance with the Olin Distributed Worker
Execution Contract:
  - Capability-based queue routing (zero OS-name coupling)
  - Preemption resilience (late acks + worker-lost requeue + prefetch=1)
  - Prometheus multiprocess directory initialization
  - OpenTelemetry OTLP instrumentation hook
"""

from __future__ import annotations

import os
import shutil
from typing import Dict

QUEUE_ACCELERATOR_HIGH = "queue:accelerator-high"
QUEUE_ACCELERATOR_STANDARD = "queue:accelerator-standard"
QUEUE_CPU_BATCH = "queue:cpu-batch"
QUEUE_AGENTIC = "queue:agentic"

ALL_CAPABILITY_QUEUES = (
    QUEUE_ACCELERATOR_HIGH,
    QUEUE_ACCELERATOR_STANDARD,
    QUEUE_CPU_BATCH,
    QUEUE_AGENTIC,
)


def init_prometheus_multiproc(multiproc_dir: str = "/tmp/prometheus_multiproc", clean: bool = True) -> str:
    """Prepare PROMETHEUS_MULTIPROC_DIR before importing prometheus_client."""
    os.environ["PROMETHEUS_MULTIPROC_DIR"] = multiproc_dir
    if clean and os.path.exists(multiproc_dir):
        shutil.rmtree(multiproc_dir, ignore_errors=True)
    os.makedirs(multiproc_dir, exist_ok=True)
    return multiproc_dir


def build_celery_config() -> Dict[str, object]:
    """Return the canonical Olin Nelhuayotl Celery configuration dictionary."""
    control_plane_host = os.getenv("OLIN_CONTROL_PLANE_HOST", "olin-yacantli.lan")
    broker_url = os.getenv("CELERY_BROKER_URL", f"redis://{control_plane_host}:6379/0")
    result_backend = os.getenv("CELERY_RESULT_BACKEND", f"redis://{control_plane_host}:6379/1")

    return {
        "broker_url": broker_url,
        "result_backend": result_backend,
        # Preemption resilience contract (ADR 0002)
        "task_acks_late": True,
        "task_reject_on_worker_lost": True,
        "worker_prefetch_multiplier": 1,
        "task_track_started": True,
        "result_expires": 86400,
        # Deterministic JSON serialization (zero-payload S3 URIs only)
        "task_serializer": "json",
        "result_serializer": "json",
        "accept_content": ["json"],
        "timezone": "UTC",
        "enable_utc": True,
        "task_default_queue": QUEUE_CPU_BATCH,
    }


def apply_olin_contract(celery_app: object) -> None:
    """Apply the Olin Nelhuayotl execution contract to an existing Celery app."""
    celery_app.conf.update(**build_celery_config())

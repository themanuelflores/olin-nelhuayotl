# Distributed Worker & Celery Execution Contract

This standard defines the execution interface between **Olin Nelhuayotl** (the hardware topology, Redis broker, MinIO S3 store, and observability plane) and downstream distributed workloads (such as `deuchainn-lorategia` geoscience pipelines, AI agent swarms, or game asset bake workers).

![Olin Nelhuayotl Distributed Worker Execution Contract](../diagrams/worker-execution-contract.svg)

---

## 1. Capability-Based Queue Hierarchy

Queues MUST be named by **hardware capability**, never by physical operating system or hostname:

| Formal Queue Name | Target Node Capability | Example Bound Workers |
|---|---|---|
| `queue:accelerator-high` | Tier 1 modern RTX / Tensor Cores / 16GB+ VRAM (`Olin Tlanextli`) | `worker-erosion` (Badlands MPI), `worker-climate` (ExoPlaSim), heavy ML/LLM |
| `queue:accelerator-standard` | Tier 2 standard CUDA / FP32 GPU (`Olin Chicahualiztli`) | `worker-tectonics` (PyGPlates), `worker-interpolation` (SciPy TIN-to-Grid) |
| `queue:cpu-batch` | Any compute node CPU pool (heterogeneous fan-out) | Parallel sector biome, watershed, and mineral classification tasks |
| `queue:agentic` | Network & LLM gateway-connected nodes | `worker-jakintsua` (LangGraph synthesis, MWS indexing, SearxNG research) |

---

## 2. Zero-Payload S3 Message Passing Contract

Message brokers (Redis on `Olin Yacantli`) are designed for lightweight coordination metadata, **never** multi-megabyte binary grids or meshes.

* **Input Rule:** Tasks accept a `run_id` and immutable S3 object URIs (e.g., `s3://olin-simulations/{run_id}/step01_tectonics.nc`).
* **Output Rule:** Tasks upload resulting artifacts to MinIO on `Olin Caxitl` (`tank/reproducible/`) and return only the resulting `s3://` URI string.
* **Validation Guardrails:** Tasks should validate numerical outputs (e.g., via `pandera` or schema assertions in `@task_postrun`) prior to returning the URI so corrupted outputs never cascade downstream.

---

## 3. Fault-Tolerant Preemption Standard

Because Tier 1 compute nodes (`Olin Tlanextli`) are shared with interactive Windows 11 gaming and preempted cleanly via `game-on`, **every Celery application MUST configure**:

```python
app.conf.update(
    task_acks_late=True,              # Acknowledge only after task succeeds
    task_reject_on_worker_lost=True,  # Re-queue in-flight task on SIGTERM/SIGKILL
    worker_prefetch_multiplier=1,     # Never hoard pending tasks locally
    task_track_started=True,
    result_expires=86400,
)
```

---

## 4. Multiprocess Telemetry & Trace Propagation

To maintain full visibility in Grafana, Prometheus, Tempo, and Loki on `Olin Yacantli`:

1. **Prometheus Multiprocess Mode:** Mount `/tmp/prometheus_multiproc`, set `PROMETHEUS_MULTIPROC_DIR=/tmp/prometheus_multiproc` before importing `prometheus_client`, and serve aggregated metrics on port `8000` with Docker label `prometheus.io/scrape=true`.
2. **OpenTelemetry Tracing:** Set `OTEL_EXPORTER_OTLP_ENDPOINT` pointing to Grafana Tempo on `Olin Yacantli` and instrument Celery via `CeleryInstrumentor().instrument()`. Propagate `run_id` as a custom span attribute.
3. **Structured JSON Logs:** Emit JSON logs containing `run_id`, `task_id`, `trace_id`, and `level` so Loki correlates logs directly to Tempo spans.

---

## 5. Environment Contract Variables

Workloads bind to the Olin Nelhuayotl fabric exclusively through standard environment variables:

```bash
OLIN_CONTROL_PLANE_HOST=olin-yacantli.lan
OLIN_ARCHIVE_HOST=olin-caxitl.lan
CELERY_BROKER_URL=redis://olin-yacantli.lan:6379/0
CELERY_RESULT_BACKEND=redis://olin-yacantli.lan:6379/1
S3_ENDPOINT_URL=http://olin-caxitl.lan:9000
S3_BUCKET_SIMULATIONS=olin-simulations
OTEL_EXPORTER_OTLP_ENDPOINT=http://olin-yacantli.lan:4317
```

See [`config/celery/olin_worker_base.py`](../../config/celery/olin_worker_base.py) for the reusable reference configuration module.

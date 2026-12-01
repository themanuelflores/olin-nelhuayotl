# ADR 0002: WSL2 Gaming Preemption Strategy (Graceful Stop vs. `docker pause`)

* **Status:** Accepted
* **Date:** 2026-11-30

## Context

`Olin Tlanextli` is a dual-purpose Windows 11 workstation equipped with an NVIDIA RTX 4080 (16 GB VRAM). It serves both as the primary high-VRAM compute node (running Ollama LLMs and GPU-accelerated simulations inside WSL2) and as an interactive 3D gaming workstation.

Initial attempts to preempt compute containers using `docker pause` failed catastrophically under Windows Display Driver Model (WDDM).

## Technical Root Cause

`docker pause` uses Linux cgroups freezer to suspend CPU thread scheduling, **but does not destroy CUDA contexts or release allocated GPU VRAM**. When a native Windows 3D game launches, WDDM detects VRAM oversubscription and begins paging inactive CUDA buffers across the PCIe bus into system DDR RAM (DirectX shared GPU memory paging), resulting in severe frame drops, micro-stutters, and driver timeouts.

## Decision

Adopt a **Total Release + Fault-Tolerant Requeue** preemption strategy:

1. **Host Watcher (`auto_game_mode_watcher.ps1`):** A lightweight native Windows PowerShell daemon (~0.05% CPU, ~15 MB RAM) runs silently via Windows Task Scheduler (staged on local NTFS disk under `%USERPROFILE%\.olin\` to avoid WSL UNC path failures) and polls for active game processes every 5 seconds, excluding launchers (`steam.exe`, `epicgameslauncher.exe`, etc.).
2. **Zero-VRAM Gaming Mode (`game-on`):** Gracefully stops compute stack containers (or cordons/drains the Kubernetes node when running `k3s`), destroying active CUDA contexts and releasing 100% of VRAM, then terminates Docker Desktop (`Docker Desktop.exe`, `com.docker.backend.exe`) to reclaim WSL2 `vmmem` RAM.
3. **Cooldown & Restore (`game-off`):** After a 15-second debounce cooldown with no active games, restarts Docker Desktop, waits for `docker info` readiness, and restores compute containers.
4. **Zero-Task-Loss Worker Contract:** All Celery/background workers scheduled onto preemptible nodes MUST enable `task_acks_late=True`, `task_reject_on_worker_lost=True`, and `worker_prefetch_multiplier=1` so interrupted jobs return cleanly to Redis on `Olin Yacantli`.

## Consequences

* **Positive:** Interactive gaming receives 100% of native VRAM and system memory with zero stutter.
* **Positive:** Long-running compute tasks automatically resume on restart without losing pipeline state.
* **Trade-off:** Interrupted tasks restart from their last S3 checkpoint rather than mid-memory frame; tasks should be decomposed into bounded, idempotent steps.

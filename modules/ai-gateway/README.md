# Module: `ai-gateway`

Capability-gated local LLM inference (**Ollama** + **OIDC JWT Gateway** + optional private **SearXNG** web-search grounding).

## Hardware Capability Guardrail

Enforces `llm_capable = true` via OpenTofu input validation so local LLM inference is never accidentally scheduled onto legacy non-RTX GPUs (such as Tier 2 Pascal nodes). Override `SEARXNG_SECRET` at runtime via `op run`.

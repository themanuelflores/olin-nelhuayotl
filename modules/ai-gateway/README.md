# Module: `ai-gateway`

Capability-gated local LLM inference (**Ollama** + **OIDC JWT Gateway** + optional private **SearXNG** web-search grounding).

## Hardware Capability Guardrail

Enforces `llm_capable = true` via OpenTofu input validation so local LLM inference is never accidentally scheduled onto legacy non-RTX GPUs (such as Tier 2 Pascal nodes). Override `SEARXNG_SECRET` at runtime via `op run`.

## Security Boundary (Ollama Isolation)

Never expose raw Ollama (`:11434`) on a subdomain, reverse proxy, Ingress, or Gateway API route. All client traffic must traverse the OIDC JWT Gateway (`gateway.<domain>`), which reaches Ollama exclusively over the private internal container/pod network (`http://ollama:11434`).

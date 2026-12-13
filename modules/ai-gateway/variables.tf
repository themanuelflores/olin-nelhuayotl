variable "llm_node_host" {
  description = "LAN hostname or IP of the Tier 1 RTX compute node (Olin Tlanextli)."
  type        = string
  default     = "olin-tlanextli.lan"
}

variable "llm_capable" {
  description = "Safety guardrail: must be true (modern RTX Tensor-core GPU required; legacy Pascal GPUs rejected)."
  type        = bool
  default     = true

  validation {
    condition     = var.llm_capable == true
    error_message = "modules/ai-gateway requires llm_capable = true (Tier 1 RTX/Tensor-core compute node such as Olin Tlanextli)."
  }
}

variable "control_plane_host" {
  description = "LAN hostname or IP of Olin Yacantli (Authentik, Redis, Weaviate)."
  type        = string
  default     = "olin-yacantli.lan"
}

variable "domain_suffix" {
  description = "DNS suffix for Authentik OIDC issuer URLs."
  type        = string
  default     = "olin.lan"
}

variable "models_dir" {
  description = "Host path for Ollama GGUF/model weights (Tier 2 reproducible storage)."
  type        = string
  default     = "/mnt/tank/reproducible/models_llm"
}

variable "ollama_image" {
  description = "Ollama container image."
  type        = string
  default     = "ollama/ollama:latest"
}

variable "gateway_image" {
  description = "OIDC-aware LLM gateway container image."
  type        = string
  default     = "ghcr.io/olin-nelhuayotl/ai-gateway:latest"
}

variable "searxng_image" {
  description = "SearXNG metasearch container image for private RAG/agent grounding."
  type        = string
  default     = "searxng/searxng:latest"
}

variable "ollama_port" {
  description = "Host port for Ollama API (local debug/internal gateway backend)."
  type        = number
  default     = 11434
}

variable "gateway_port" {
  description = "Host port for the OIDC-authenticated LLM gateway."
  type        = number
  default     = 6666
}

variable "searxng_port" {
  description = "Host port for SearXNG metasearch API."
  type        = number
  default     = 8889
}

variable "enable_searxng" {
  description = "Include private SearXNG web-search grounding service."
  type        = bool
  default     = true
}

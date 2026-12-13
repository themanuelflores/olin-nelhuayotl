variable "host" {
  description = "LAN hostname or IP of the node running MultiWikiServer and MCP services."
  type        = string
  default     = "olin-chicahualiztli.lan"
}

variable "control_plane_host" {
  description = "LAN hostname or IP of Olin Yacantli (PostgreSQL, Authentik, Weaviate)."
  type        = string
  default     = "olin-yacantli.lan"
}

variable "ai_gateway_host" {
  description = "LAN hostname or IP of the Tier 1 RTX LLM node (Olin Tlanextli)."
  type        = string
  default     = "olin-tlanextli.lan"
}

variable "domain_suffix" {
  description = "DNS suffix for Authentik OIDC and reverse proxy bindings."
  type        = string
  default     = "olin.lan"
}

variable "wiki_data_dir" {
  description = "Persistent host path for MultiWikiServer datasets (decoupled from private git content)."
  type        = string
  default     = "/mnt/tank/persistent/docs/mws"
}

variable "weaviate_data_dir" {
  description = "Persistent host path for Weaviate vector index storage."
  type        = string
  default     = "/srv/olin/weaviate"
}

variable "mws_image" {
  description = "Container image for TiddlyWiki MultiWikiServer."
  type        = string
  default     = "ghcr.io/olin-nelhuayotl/tiddlywiki-mws:latest"
}

variable "mcp_server_image" {
  description = "Container image for the MultiWikiServer MCP bridge."
  type        = string
  default     = "ghcr.io/olin-nelhuayotl/mws-mcp-server:latest"
}

variable "tiddlywiki_port" {
  description = "Host HTTP port for MultiWikiServer."
  type        = number
  default     = 8088
}

variable "mcp_port" {
  description = "Host HTTP port for the MWS MCP server."
  type        = number
  default     = 8001
}

variable "weaviate_port" {
  description = "Host HTTP port for Weaviate."
  type        = number
  default     = 8081
}

variable "enable_mcp_server" {
  description = "Include the MWS MCP server for AI agent read/write integration."
  type        = bool
  default     = true
}

variable "enable_weaviate" {
  description = "Include the Weaviate semantic vector database service."
  type        = bool
  default     = true
}

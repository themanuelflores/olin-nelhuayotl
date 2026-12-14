# Module: `knowledge-mws`

Generic **MultiWikiServer (TiddlyWiki) + MCP Server + Weaviate** semantic knowledge stack decoupled from private note datasets. Routes LLM embeddings/synthesis exclusively to the Tier 1 RTX node (`Olin Tlanextli`) and binds read/write access to Olin Nelhuayotl's core RBAC policies (`policy-knowledge-read` / `policy-knowledge-write`).

## PostgreSQL Prerequisite

Before starting MultiWikiServer against PostgreSQL on `Olin Yacantli`, ensure the dedicated `tiddlywiki` role and `tiddlywiki` database exist (otherwise Prisma fails startup with `P1000: Authentication failed`). Supply `PG_PASS_TIDDLYWIKI` via `op run` when creating/updating the role.

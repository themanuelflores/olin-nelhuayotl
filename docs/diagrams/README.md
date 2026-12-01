# Architecture Diagrams (D2)

All architecture diagrams in **Olin Nelhuayotl** are authored as text-as-code using **[D2](https://d2lang.com/)** (MPL-2.0) and pre-compiled into adaptive light/dark **SVG** files so they render crisply and reliably inside Antigravity IDE, VS Code, and GitHub Markdown viewers.

## Diagram Index

| Source | Rendered SVG | Purpose |
|---|---|---|
| [`network-topology.d2`](network-topology.d2) | [`network-topology.svg`](network-topology.svg) | 4-node Olin Nelhuayotl hardware & network topology |
| [`orchestration-and-iac.d2`](orchestration-and-iac.d2) | [`orchestration-and-iac.svg`](orchestration-and-iac.svg) | Terragrunt + OpenTofu + Dockhand/Compose vs. Kubernetes (`k3s`) |
| [`service-catalog.d2`](service-catalog.d2) | [`service-catalog.svg`](service-catalog.svg) | Optional Hobbyist & Indie Studio Add-On Catalog |
| [`worker-execution-contract.d2`](worker-execution-contract.d2) | [`worker-execution-contract.svg`](worker-execution-contract.svg) | Capability-based Celery queues, Redis broker, MinIO S3 handoff |
| [`rbac-hierarchy.d2`](rbac-hierarchy.d2) | [`rbac-hierarchy.svg`](rbac-hierarchy.svg) | First-principles 3-tier Authentik RBAC (Personas, Capabilities, Scopes) |
| [`node-conditioning.d2`](node-conditioning.d2) | [`node-conditioning.svg`](node-conditioning.svg) | Node conditioning playbooks & universal 3-point cluster handshake |
| [`repo-topology.d2`](repo-topology.d2) | [`repo-topology.svg`](repo-topology.svg) | Public framework (`olin-nelhuayotl`) vs. private repositories |

## Re-Rendering After Edits

```bash
brew install d2
./scripts/render-diagrams.sh
```

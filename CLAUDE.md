# CLAUDE.md

Guidance for Claude Code when working in this repository.

## Project

**Autonomous Customer Support & Resolution Platform (ACSRP).** A multi-agent AI platform that understands, investigates, retrieves, decides, acts (under policy and human approval), escalates and remembers. It is also the capstone of a training program ("AI Customer Resolution Engineer"). The same application is deployed independently on AWS, Azure and GCP; it is not one deployment spanning all three.

Current state: **documentation only** (baseline v1.0, 2026-12-22). No code exists yet.

## Documentation (source of truth)

| File | Purpose |
|---|---|
| `docs/README.md` | Index, reading paths, conventions |
| `docs/01-BRD.md` | Business: objectives (BO), KPIs, business requirements (BR), business rules (BRL), ROI, risks |
| `docs/02-PRD.md` | Product: personas, use cases (UC), 180 FRs with acceptance criteria, NFRs, policies, UX |
| `docs/03-HLD.md` | Architecture: components, agents, RAG, MCP, HITL, guardrails, security, multi-cloud, ADR-001..015 |
| `docs/04-LLD.md` | Implementation: DDL, Redis/Qdrant, APIs, LangGraph code, tools, config, Helm, Terraform, CI/CD |

The files are large (the LLD is about 22k lines). Use `grep -n "^## \|^### "` to find sections, then read with offset/limit. Do not read whole files.

## Rules when editing the docs

- Keep canonical names and IDs consistent across all four documents: services, AI agents, graph nodes, MCP tools, tables, endpoints, roles, permissions, enums, thresholds. A change in one document must be reflected in the others.
- Section numbers are fixed and cross-referenced (e.g. "HLD §9.3"). Do not renumber.
- ID ranges: BRD `OQ-01..29`; PRD `OQ-30..59`; HLD `TQ-01..29`; LLD `TQ-30..71`.
- Requirements use RFC 2119 SHALL/SHOULD/MAY. Priorities are MoSCoW; releases are MVP / R1 / R2.
- Mermaid: quote every flowchart label, use single-token erDiagram types, and no special characters in sequence messages. Keep diagrams renderable on GitHub.
- Each document has a generated `<details>` table of contents. Update it if you add or rename headings.
- Business figures use the fictional tenant **AcmeCloud** and are labelled "illustrative".
- Use role names, never real people. Use they/them for personas.

## Key technical decisions (do not silently change)

- **Agents:** LangGraph supervisor graph with six AI agents (Supervisor, Customer, Knowledge/RAG, Troubleshooting, Resolution, Escalation) plus deterministic guard/policy nodes.
- **LLM:** Claude Opus 5.5 (`claude-opus-5-5`) behind an LLM Gateway, with `output_config.effort` set per node. The cloud endpoint is Bedrock (AWS), Microsoft Foundry (Azure) or Vertex AI (GCP). Never send `temperature`, `top_p` or `top_k`, assistant prefill, `budget_tokens`, or forced `tool_choice`. Structured outputs use `output_config.format`.
- **Stack:** Next.js dashboard (BFF pattern), FastAPI (`core-api`, `channel-gateway`), async `agent-runtime` consuming Redis Streams, Celery worker. PostgreSQL with Row-Level Security; Redis split into `redis-cache` and `redis-queue`. Qdrant hybrid dense + BM25 retrieval with RRF and a reranker; TEI serves bge-m3 and bge-reranker-v2-m3. Keycloak OIDC.
- **Actions:** risk tiers R0–R3, executed through the client-side Tool Gateway and 6 MCP servers. R2/R3 need human approval plus a single-use Approval Grant Token.
- **Policy decisions:** `allow | require_approval | step_up | hold | deny`. Dual approval ships at R1.
- **Deployment:** Kubernetes + Helm + Terraform; the same images and chart run on all three clouds.

## Working preferences

- The user has a limited daily AI budget. Prefer small models (Haiku or Sonnet) for subagents, make targeted reads, and keep replies concise.
- When generating large documents, write them in resumable parts (append-only) so a budget limit or timeout does not lose progress.

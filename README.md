# ACSRP Project Documentation

**Autonomous Customer Support & Resolution Platform (ACSRP)**: a multi-agent AI platform that understands,
investigates, retrieves, decides, acts (under policy and human approval), escalates and remembers. It resolves
customer issues end-to-end instead of only drafting answers. The same application is deployed independently on
AWS, Azure and Google Cloud.

All documents are version 1.0, status "Baseline for Review", dated 2026-12-22.

## Documents

| # | Document | ID | Question it answers | Primary audience |
|---|---|---|---|---|
| 1 | [Business Requirements Document (BRD)](01-BRD.md) | ACSRP-BRD-001 | Why are we building this, for whom, and how do we measure success? | Sponsors, support leadership, finance, compliance, program/instructors |
| 2 | [Product Requirements Document (PRD)](02-PRD.md) | ACSRP-PRD-001 | What exactly must the product do, and how do we accept it? | Product, UX, QA, engineering leads, learners |
| 3 | [High-Level Design (HLD)](03-HLD.md) | ACSRP-HLD-001 | How is the system structured, and why these technologies and patterns? | Architects, engineering, security, SRE, learners |
| 4 | [Low-Level Design (LLD)](04-LLD.md) | ACSRP-LLD-001 | How is each component built: schemas, APIs, code, configuration and deployment? | Engineers and learners implementing the platform |

## Suggested reading paths

| Reader | Path |
|---|---|
| Executive / sponsor | BRD §2 (Executive Summary) → BRD §5 (KPIs) → BRD §13 (Cost-Benefit) → BRD §14 (Risks) → BRD §20 (Roadmap) |
| Support leadership | BRD §8–§9 (as-is / to-be) → BRD §12 (Business Rules) → PRD §9–§10 (autonomy, approvals, escalation) → PRD §13 (UX) |
| Product / QA | PRD §4–§5 (personas, use cases) → PRD §7 (all 180 functional requirements with acceptance criteria) → PRD §12 (NFRs) → PRD §20–§21 (traceability, acceptance testing) |
| Architect / security | HLD §2–§5 (principles, overview, components, multi-agent design) → HLD §9–§11 (MCP, human-in-the-loop, guardrails) → HLD §15 (security) → HLD §24 (ADRs) |
| AI engineer | HLD §5–§8 (agents, LLM gateway, agentic RAG, memory) → LLD §17–§23 (LangGraph, agent specs, LLM gateway, prompts) → LLD §24–§29 (tools, policy, guardrails, RAG) → LLD §34 (evaluation) |
| Backend engineer | LLD §2–§8 (standards, repo, services, PostgreSQL DDL, Redis, Qdrant, storage) → LLD §9–§16 (APIs, auth, RBAC, rate limiting) → LLD §33 (background processing) |
| Frontend engineer | PRD §13–§14 (UX, customer experience) → LLD §36–§37 (dashboard, chat widget) → LLD §10–§12 (API contracts) |
| Platform / SRE | HLD §17–§23 (async, observability, deployment, multi-cloud, capacity, DR) → LLD §35 and §38–§44 (observability, resilience, config, containers, Kubernetes, Terraform, CI/CD, testing) |
| Learner (training program) | BRD §19 (learning outcomes and modules M01–M15) → then follow the module-to-section mapping there |

## How the documents fit together

```mermaid
flowchart LR
  brd["BRD<br/>BO, KPI, BR, business rules"] -->|"BR IDs"| prd["PRD<br/>FR, NFR, UC, policies"]
  prd -->|"FR and NFR IDs"| hld["HLD<br/>components, ADRs"]
  hld -->|"components and decisions"| lld["LLD<br/>schemas, APIs, code, deploy"]
  prd -->|"acceptance criteria"| lld
```

Traceability runs end to end:
- Business objectives (`BO-01`–`BO-09`) and KPIs (`KPI-01`–`KPI-15`) lead to business requirements (`BR-01`–`BR-24`) in the BRD.
- Business requirements lead to functional and non-functional requirements (`FR-<MODULE>-NNN`, `NFR-<CATEGORY>-NN`) in the PRD. The full matrix is PRD §20.
- Requirements map to components and decisions (`ADR-001`–`ADR-015`) in HLD §26, and to implementation sections in LLD §45.

## Conventions used across all documents

| Item | Convention |
|---|---|
| Requirement keywords | SHALL / SHOULD / MAY as defined in RFC 2119 |
| Priority and release | MoSCoW (Must / Should / Could) and release MVP / R1 / R2 |
| ID ranges | BRD: `BO`, `KPI`, `SH`, `BR`, `BRL`, `CR`, `ASM`, `CON`, `DEP`, `RSK`, `OQ-01..29`. PRD: `P`, `UC`, `FR`, `NFR`, `PASM`, `PDEP`, `PRSK`, `OQ-30..59`. HLD: `ADR`, `TRSK`, `TD`, `TQ-01..29`. LLD: `TQ-30..71` |
| Reference tenant | **AcmeCloud**, a fictional SaaS file sync-and-share company. All baseline and cost figures based on it are labelled *illustrative* |
| Diagrams | Mermaid (renders on GitHub and in VS Code). Every diagram has been syntax-checked with the Mermaid parser |
| Code | Python 3.12 / FastAPI / LangGraph, TypeScript / Next.js, PostgreSQL, Redis, Qdrant, Helm, Terraform. Code blocks have been syntax-checked |
| Cross-references | Written as "HLD §9.3", using the fixed section numbers |

## Key decisions at a glance

| Area | Decision | Where |
|---|---|---|
| Orchestration | LangGraph supervisor graph with six AI agents (Supervisor, Customer, Knowledge/RAG, Troubleshooting, Resolution, Escalation) and deterministic guard/policy nodes | HLD §5, ADR-001 |
| LLM | Claude Opus 5.5 (`claude-opus-5-5`) behind an LLM Gateway, with per-node effort levels. Each cloud uses its native Claude endpoint: Amazon Bedrock, Microsoft Foundry or Vertex AI | HLD §6, ADR-002 |
| Retrieval | Hybrid dense + BM25 retrieval in Qdrant with RRF fusion, cross-encoder reranking and a corrective re-retrieval loop. Self-hosted bge-m3 and bge-reranker-v2-m3 | HLD §7, ADR-003/004 |
| Actions | Every tool call goes through a client-side Tool Gateway into six MCP servers. Four risk tiers (R0–R3); R2/R3 require human approval and a single-use Approval Grant Token | HLD §9–§10, ADR-007 |
| Safety | Five guardrail layers (G1 input to G5 runtime) mapped to the OWASP Top 10 for LLM Applications 2025. Customer-facing text is released only after the output guard passes | HLD §11, ADR-015 |
| Data | PostgreSQL system of record with Row-Level Security per tenant. Redis split into cache and queue deployments. Transactional outbox for domain events | HLD §13–§14, LLD §5–§6 |
| Platform | Kubernetes + Helm + Terraform. The same images and chart run on AWS, Azure and GCP, with cloud specifics isolated in adapters and values files | HLD §20–§21, ADR-010 |

## Open items

Unresolved points are tracked as open questions (`OQ-NN`, business/product) and technical questions (`TQ-NN`). Each
has an owner role and a due phase: BRD §16.4, PRD §8.10 and §19.4 for business and product items; HLD §2.11
and §25 and the LLD's section-level lists for technical items.

---
paths:
  - "docs/**"
---
# Documentation rules

- docs/01-BRD.md, 02-PRD.md, 03-HLD.md, 04-LLD.md share canonical names, IDs and numbers; change all affected docs together.
- Section numbers are fixed and cross-referenced (e.g. "HLD §9.3"); never renumber.
- ID ranges: BRD OQ-01..29, PRD OQ-30..59, HLD TQ-01..29, LLD TQ-30..71.
- Requirements use SHALL/SHOULD/MAY; priority MoSCoW; release MVP/R1/R2.
- Mermaid: quote every flowchart label; erDiagram types are single tokens; plain words in sequence messages.
- Regenerate the <details> table of contents when headings change.
- Figures for AcmeCloud are labelled "illustrative"; use role names, they/them for personas.

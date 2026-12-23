---
name: cost-report
description: Show Claude Code cost for the last 7 days, cache-read share of input tokens, and per-agent cost if available.
model: haiku
---
Run the usage report in scripts/claude_usage/ (see its README). If the script does not exist yet, say so and fall back
to /cost for the current session. Report: total cost, input/output tokens, cache-read share of input tokens
(cache_read / (input + cache_write + cache_read)), and cost per agent type if the usage data includes agent identity;
otherwise state "per-agent breakdown unavailable on this version". Flag a cache-read share drop versus the prior week.
$ARGUMENTS

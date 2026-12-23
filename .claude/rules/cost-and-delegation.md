# Cost and delegation (applies everywhere)

- Finish one task before starting another; keep a session to one topic.
- Do not edit CLAUDE.md, .claude/rules, agents, skills or settings during a session (it breaks the prompt cache); change them between sessions.
- Do not add or remove MCP servers mid-session; avoid /model switches unless the task needs it.
- Batch questions to the user.
- Use the skills: /plan -> /implement -> /review; /consult-opus for one hard question; /cost-report weekly.
- Send long output (logs, test runs) to the log-triage agent; use Explore (Haiku) for searches.
- Opus only via planner, architect and opus-consultant; routine work on Sonnet; search and digests on Haiku.
- Read large docs selectively: grep headings, then Read with offset/limit.
- Commit only after review and green checks.

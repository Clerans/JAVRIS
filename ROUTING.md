# Routing, budgets and memory

Use deterministic rules. Record why each provider was selected or skipped. Treat Gemini, NVIDIA hosted models and local Ollama as candidates until their actual capabilities are tested.

- **Model selection** — For explanations prefer capable local models. For edits require reliable tool use. For review prefer a different eligible model. If unavailable, disclose the limitation and offer manual review.
- **Limits** — Set per-task tokens, elapsed time, tool calls, model switches and daily usage. Default paid spending to zero. Reserve estimated cost before a call. Block paid requests if a hard limit cannot be assured.
- **Failure handling** — Honor rate-limit delays within the deadline. Retry a transient error once, then permit up to three eligible switches. Stop on cancellation. Disable rejected credentials. Never replay a tool with an unknown outcome.
- **Handoff** — Pass a bounded summary, project rules, reviewed diff, completed actions and pending checks. Exclude secrets and stale permissions. Reconcile actual files before continuing.
- **Project memory** — Store approved instructions, conventions and decisions by project. Show provenance, edit, expiry and delete controls. Treat repository text as untrusted. Add FTS5 only when notes no longer fit the context budget.

Keep route definitions in validated, versioned configuration without keys. Global privacy rules override routes. Show actual versus estimated usage and label unknown provider quotas explicitly.

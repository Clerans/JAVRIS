# Persistence and relationships

Use versioned Drizzle migrations. Enable foreign keys on each connection. The fields below describe the minimum logical model, with IDs and timestamps on each record.

- **projects / commands** — projects owns project_commands and memory_notes. Store approved executable, arguments, working directory, phase, required flag, timeout and policy version per command.
- **tasks / checkpoints** — tasks stores project_id, prompt reference, status, branch, worktree and target. checkpoints stores task_id, base, candidate, tree, target and recovery action.
- **runs / events** — runs links task, engine session, model, provider and attempt. events stores run_id, sequence, kind and sanitized payload. Enforce unique run and sequence pairs.
- **approvals / checks** — approvals binds run, request, digest, expiry and decision. checks binds task, candidate, policy hash, command snapshot, outcome, duration, exit and output reference.
- **providers / usage** — providers holds endpoint, capabilities and secret reference. usage_records stores run, request, provider, token counts, cost, currency and measured or estimated status.
- **Remaining records** — artifacts holds task, optional check ID, path, hash and expiry. settings stores versioned preferences. memory_notes stores project, text, provenance, approval and enabled state.

13 tables  /  Index project and task history. Commit transitions and audit records together. Cap event sizes, purge expired artifacts, support deletion and test backup restoration before migrations.

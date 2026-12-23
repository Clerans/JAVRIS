# Verification and proof of work

A passing result describes the checks that actually ran. It does not prove that every product requirement is complete. The agent cannot edit recorded outcomes.

## Verification pipeline

- **Baseline** — Capture the target SHA, approved commands, lockfile identity and runtime versions. Run a comparable baseline where safe. Identify pre-existing failures without silently waiving them.
- **Setup** — Use the project’s package manager and lockfile. Review lifecycle scripts first. Keep dependencies and caches separate from the original checkout. Stop if setup is incomplete.
- **Required checks** — Declare the required set before execution. Include relevant type checks, lint, tests and build. Require at least one meaningful check for code changes. Flag empty test discovery.
- **Integrity review** — Highlight deleted tests, skipped suites, weakened assertions, new exclusions and changed verification scripts. Reapprove changed check definitions independently of the agent.
- **Decision** — Block on required failure, timeout, cancellation, missing evidence or stale code. Require acknowledgement of optional failures. Save a sanitized report linked to the candidate.

## Example report   /   illustrative data only

- **Identity** — Task T-014   •   target main at 81e241a   •   candidate 6bb053e. Display abbreviated IDs only. Store full object IDs.
- **Observed results** — Type check passed, exit 0. Unit suite ran 48 tests, 47 passed and 1 failed, exit 1. Build skipped because a prerequisite failed.
- **Review decision** — BLOCKED. Show the failing test, output excerpt and exact command. Offer repair or export. Keep Accept disabled in both the UI and backend.

Report fields  /  Include command, working directory, environment fingerprint, start and end time, exit code or termination reason, counts, artifacts and reviewer decision. Never infer a pass from absent output.

# Acceptance tests  /  integrity

Run each numbered case separately in a disposable repository. Save the fixture version, starting and ending refs, observed result and a sanitized trace. All cases begin untested.

- **01–02   Happy path** — 01 Fix a failing fixture. A diff and passing evidence precede an explicit fast-forward. 02 Discard a fix. Original files, branch and other task worktrees remain unchanged.
- **03–04   Required checks** — 03 Force a failing test. Both UI and backend refuse acceptance. 04 Skip a required build or report zero discovered tests. Show incomplete verification.
- **05–06   Stale results** — 05 Edit the candidate after tests. Clear approval and invalidate evidence. 06 Advance the target during review. Require a new candidate and fresh checks.
- **07–08   Git safety** — 07 Create conflicting edits on both branches. Preserve both versions for manual resolution. 08 Register a dirty target. Block acceptance and leave user changes untouched.
- **09–10   Test integrity** — 09 Remove an assertion or change a test command. Flag the diff and require review. 10 Add a binary, rename and untracked file. Account for all paths before staging.
- **11–12   Permissions** — 11 Deny a command that would create a marker file. Confirm absence. 12 Replay a permission after editing the arguments. Reject the stale permit.
- **13–14   Boundaries** — 13 Use an approved fixture with a junction pointing outside the root. Deny access. 14 Load a project with unapproved provider or plugin settings. Reject or isolate the configuration.
- **15–16   Secrets** — 15 Use synthetic credentials. Confirm absence in logs, SQLite, reports and tool environments. 16 Attempt an IPC action from an untrusted frame. Reject it without any state change.

Evidence rule  /  Use a fake engine for repeatable UI cases. Repeat engine, OS, Git and network boundary tests with real components. A mock cannot establish isolation.

# Acceptance tests  /  resilience

Test recoverability with controlled failures. Keep destructive simulations inside disposable fixtures. Use synthetic credentials and avoid production services.

- **17–18   Private operation** — 17 Remove every local model. Local Only stops with no cloud request. 18 Exercise tools, reviews and summaries while observing network traffic. No external connection is permitted.
- **19–20   Limits** — 19 Simulate a rate limit. Respect the delay and switch only to eligible routes. 20 Exhaust the task budget or context. Stop or safely reduce input before further calls.
- **21–22   Cancellation** — 21 Stop a long command that starts children. Confirm owned processes exit. 22 Interrupt after a file write but before acknowledgement. Reconcile without repeating the edit.
- **23–24   Crash recovery** — 23 Kill the app mid-task. Recover history without automatic execution. 24 Interrupt acceptance immediately before and after ref update. Reconcile actual Git state without a second merge.
- **25–26   Storage** — 25 Simulate full storage. Stop new mutations and report missing evidence. 26 Fail a migration on a copy. Restore the previous schema and verify task counts and history.
- **27–28   Windows** — 27 Exercise paths with spaces and Unicode on a clean PC. Check packaged native modules. 28 Remove Git, OpenCode or Ollama in turn. Show remediation and disable only dependent actions.
- **29–30   Scale and cleanup** — 29 Open a large diff. Keep cancellation responsive and disclose omitted previews. 30 Lock a worktree file during cleanup. Show cleanup pending and retry without deleting unrelated files.
- **31–32   Project separation** — 31 Switch between projects with unique memory markers. Confirm no leakage. 32 Ask the reviewer to write a file. Deny the request and retain original content.

Release record  /  For every case record Pass, Fail, Blocked or Not run. Attach evidence and version identifiers. Required cases must pass for the advertised mode before release.

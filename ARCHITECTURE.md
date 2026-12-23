# What JAVRIS will deliver

JAVRIS is a personal Windows application for supervising coding tasks. You keep editing in VS Code or Antigravity. JAVRIS prepares a separate checkout, shows the changes and verifies the result.

## How to use this specification

- **03–05   Architecture** — Read the component boundaries, technology choices and OpenCode adapter contract before writing integration code.
- **06–08   Controls** — Configure project privacy, command permissions, credentials and recovery before allowing real repository changes.
- **09–11   Evidence** — Implement the Git acceptance rule, verification report and database schema as one connected workflow.
- **12–14   Experience** — Choose eligible models, manage project memory and build the workspace around the review decision.
- **15–18   Delivery** — Use the phased build instructions, test matrix and release checklist. Record the actual results for each gate.

## Scope and release boundary

- **First useful release** — One active task at a time. A user can reject a command, inspect every change, run independent checks and accept or discard a fix.
- **Full personal V1** — Add budgeted model fallback, project notes, a read-only reviewer, external editor launch and a clean-machine installer.
- **Deferred** — Full IDE, embedded terminal, parallel agents, vector retrieval, mobile control and commercial distribution. Keep NAE optional until its adapter passes the same tests.

Status  /  Proposed engineering baseline. Version 1.1 supersedes the 11-page plan for development. No implementation, hardware compatibility or test pass is certified by this document.

# System architecture

The renderer displays information. The Electron main process authorizes actions. The engine and check runner operate in separate processes with explicit limits.

## How data crosses the boundaries

- **Model calls** — OpenCode reads and edits the task worktree. JAVRIS passes a permitted model and scoped configuration. Enforce network restrictions outside the engine where required.
- **Verification** — The check runner reads the candidate checkout independently of the model. It returns results to the task manager. The engine cannot grant itself a passing result.
- **Persistence** — Only the main process writes task state. Filter events before writing SQLite or displaying them. Keep encrypted key material separate from operational records.
- **Failure boundary** — If a process exits unexpectedly, stop new actions and reconcile the actual checkout, process ownership and engine session before offering recovery.

Diagram convention  /  Arrows show control and ownership. The engine also accesses the worktree. Separate processes improve fault handling but do not impose filesystem or network isolation.

# OpenCode integration contract

Treat these names as JAVRIS interfaces. Map them to a pinned OpenCode release after checking the actual API. Record the release, SDK, configuration and compatibility tests together.

- **probe()** — Return version, supported events, model capabilities, auth status and permission controls. Disable unsupported modes with a clear reason.
- **start(scope)** — Bind the child to a task, canonical worktree, allowed providers and policy snapshot. Use loopback only, a fresh secret and a readiness timeout. Reject unexpected listeners.
- **createSession(task)** — Return a stable engine session ID. Save it before submitting the prompt. Never attach another project’s session.
- **submit(session, input)** — Include a request ID, selected model and bounded context. Persist intent first. Do not assume that a timeout means nothing happened.
- **events(session, cursor)** — Normalize progress, tool requests, approvals, usage, completion and failure. Deduplicate by stable ID where available. Reconcile gaps instead of inventing events.
- **decide(request, result)** — Bind a single-use permit to a run, request, action digest and expiry. Reject stale or altered requests. A closed approval prompt never implies permission.
- **cancel() / dispose()** — Cancel generation and owned tools, verify process exit and close the local server. Escalate incomplete shutdown to recovery.
- **inspect(session)** — Compare active work with persisted intent after reconnect. If inspection or resume is unavailable, require an explicit restart from a reviewed checkpoint.

## Integration gate

- **Pass condition** — Demonstrate session start, real streamed events, deny and allow, cancellation and two provider paths in a disposable repository. Store redacted transcripts and exact versions.

An unavailable capability must appear as unavailable in the UI. Do not silently substitute a different model, broader permission or simulated success.

# Task lifecycle and recovery

Keep durable task state separate from individual model attempts. Record each transition and its reason before exposing a new action in the interface.

- **Repair loop** — Return failed work to Running only within the approved repair budget. Default to two repair attempts. Invalidate earlier approvals and rerun affected checks against the new candidate.
- **Stop now** — Mark Stopping, close approval requests, cancel streams, retries and fallbacks, then terminate owned descendants. Verify exit before marking Cancelled. Preserve a recoverable worktree.
- **Unexpected exit** — On restart, mark unfinished runs Interrupted. Inspect process ownership, engine session, branch, candidate and target. Never auto-resume a command with unknown effects.
- **Recovery required** — If ownership, cleanup or merge outcome is uncertain, lock mutation controls. Show actual paths and commits. Offer a safe inspection, retry or export after reconciliation.
- **Discard** — Confirm the exact task and any uncommitted files. Remove only owned worktrees and branches after checking for outside changes. Record cleanup failures separately.

Terminal outcomes include Accepted, Discarded, Cancelled and Failed. A failed check remains reviewable. If acceptance already updated the target, record that fact even after a crash.

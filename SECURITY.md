# Privacy and execution policy

Pick a data policy and an execution mode independently. A local model does not prevent a tool from sending data elsewhere. Apply policy before the first prompt, including setup and review.

## Data policy  /  filter before model selection

- **Open** — Permit explicitly configured local and cloud endpoints, including free tiers. Apply cost caps and secret filtering. Never assume public disclosure is acceptable.
- **Restricted** — Allow local inference and specifically approved cloud endpoints under reviewed terms. Exclude free cloud routes. Payment alone confers no approval.
- **Local Only** — Default for confidential or unclassified projects. Allow only verified local inference and required loopback services. Block external traffic from the engine, tools and checks. Stop if enforcement is unavailable.

## Execution mode  /  control what code may run

- **Read Only** — Allow bounded reads of approved files and analysis. Deny writes, shell access, plugins with side effects and external tools. Exclude secret paths and unrelated directories.
- **Trusted Workspace** — Use only for known repositories. Allow scoped edits and approved commands. Display the residual risk of running under your Windows identity.
- **Isolated Workspace** — For unfamiliar code, use a disposable VM or validated equivalent with restricted mounts, credentials and network. Defer in-app provisioning. Refuse unsafe execution when isolation is missing.

## Policy conflicts

- **Strictest rule wins** — Combine project, user and runtime limits. Inspect engine settings, plugins, MCP servers, auxiliary models and telemetry. Reject unknown effective configuration. Re-evaluate on every route or permission change.

Local Only acceptance test  /  Observe outbound traffic during setup, tool use, generation, summaries, review and forced fallback. A blocked model request alone is insufficient evidence.

# Permissions and credentials

Apply the same authorization rules to agent requests and JAVRIS-owned setup or test processes. Use explicit deny rules before evaluating approvals.

- **Allow within scope** — Read approved project files. In trusted editing mode, permit ordinary edits inside the task root. Resolve Windows junctions, symlinks and canonical paths before access.
- **Ask once per action** — Show executable, arguments, working folder, requested network access, likely effects and timeout. Require a new decision if anything changes. Never auto-approve model-generated shell text.
- **Deny by default** — Block outside paths, credential files, production data, push, deployment, database migrations and changes to Git internals by the agent. Keep acceptance in the trusted Git service.
- **Project scripts** — Treat install, lint, test and build as code execution. Show changes to package scripts, lockfiles, hooks, CI and test settings. Approve setup separately. Use disposable test data.
- **Engine configuration** — Load only reviewed providers and tools. Check project overrides before launch. If a required restriction cannot be enforced, disable that mode and explain why.

## Secrets and desktop boundary

- **Key lifecycle** — Use a trusted credential entry surface and Electron safeStorage for local encryption. Fail closed when unavailable. Store only references in app records. Support rotation and deletion.
- **Child environment** — Use a minimal environment. Verify engine credential caches and child inheritance. Prefer a scoped broker when direct injection exposes long-lived keys. Redact before persistence, rendering and export.
- **IPC and rendering** — Enable sandbox and context isolation. Disable Node integration, arbitrary navigation and new windows. Validate sender, frame, schema and ownership. Use a restrictive CSP and render untrusted output as text.

Approval is a user decision, not a sandbox. A shell command can start other programs. Use OS restrictions or a VM whenever a hard boundary is required.

# Accept only the tested change

Use a fast-forward-only V1 acceptance path. This removes ambiguity about the merge result. If the target moves, prepare and verify a fresh candidate.

- **01   Prepare** — Require a supported Git repository, clean target and no pending operation. Record canonical roots, target ref and base SHA. Reject detached or ambiguous targets for V1.
- **02   Capture** — Review tracked and untracked files, deletions, renames, file modes, binaries and sensitive changes. Exclude secrets and generated output. Explicitly stage intended paths. Record candidate SHA and tree.
- **03   Verify** — Require target ancestry and a clean candidate. Run approved checks in a fresh candidate checkout with controlled dependencies. Recheck source integrity after setup and checks. Reject unexpected files or changed inputs.
- **04   Accept** — Freeze engine edits. Require user approval bound to target, candidate and check policy. Serialize app operations. Recheck target ref, clean status and tested SHA. Use Git fast-forward-only integration with the exact SHA.
- **05   Reconcile** — Check the resulting target SHA and worktree status. Record adoption before cleanup. If an external change races the operation, stop and inspect. Never force-reset the user’s checkout.

A moved target invalidates approval. Integrate its new base in a separate task checkout, resolve conflicts explicitly and repeat review and verification. For rollback, propose a reviewed revert.

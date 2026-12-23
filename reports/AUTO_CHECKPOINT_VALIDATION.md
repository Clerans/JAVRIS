# Automatic checkpoint utility validation

Date: 2026-12-23. Scope: backup utility only; this is not Phase 0 acceptance.

`powershell.exe -NoProfile -File scripts/Test-AutoCheckpoint.ps1` exited 0 with 11 passing cases in disposable local repositories outside OneDrive: clean index after checkpoint, timestamp format, normal push, unchanged tree, environment-file exclusion, synthetic credential rejection, preservation of user staging, wrong remote, wrong branch, separate-process lock contention, and remote advancement stopping the worker.

Project validation with `pnpm --config.verifyDepsBeforeRun=false run <script>`: typecheck 0; lint 0; Vitest 0 (4 tests). The unmodified pnpm commands stalled before script output and were interrupted; the invocation-only setting avoided the existing dependency verification stall. No persistent dependency setting was relaxed.

`verify:phase0` exited 1 as expected for the incomplete implementation. Local diagnostics, Ollama response envelopes, native streaming, synthetic fixture and system Node SQLite passed their limited probes. Structured tool calling failed. OpenCode integration, packaged Electron SQLite, network isolation and cloud provider gates remain blocked. No failed or unavailable gate is counted as passed.

Secret screening is heuristic and conservative, not proof that arbitrary text contains no secrets. Unknown types, oversized content and suspected secrets stop automatic backup. No independent QA or owner acceptance of Phase 0 is asserted.

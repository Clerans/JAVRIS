# Phase 0

- **0    Feasibility** — Record OS, RAM, GPU, VRAM, Git, Electron and engine versions. Pin API and prove session, streaming, denial, cancellation and local versus cloud behavior. Smoke-test packaged SQLite in a disposable fixture.

Create an isolated temporary Git fixture with a failing arithmetic test and no user files. Record baseline failure. Probe the reported OpenCode build against its actual schema. Use a loopback-only authenticated server. Confirm streamed events, deny a marker-file command, verify no marker, then allow a harmless action and cancel a child process. Check no descendant remains. Test a small local prompt and a separately authorized synthetic cloud prompt. Record a blocked gate if either is unavailable. Demonstrate Local Only network isolation independently. Package a minimal Electron SQLite write/read/reopen probe. No real repositories.

Follow AGENTS.md. Record observed results in HANDOFF.md. A blocked required check keeps this phase open.

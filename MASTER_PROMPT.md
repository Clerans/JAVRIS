# Developer handoff and references

Use the following instruction with this specification for each phase. Start with phase 0. Keep implementation results separate from design decisions.

## Reusable build instruction

- **Scope** — Implement only the selected phase of JAVRIS v1.1. Inspect the repository and existing work first. List files, assumptions, risks and the gate to demonstrate. Preserve user edits and exclude production data.
- **Implementation** — Use strict TypeScript and the module boundaries on pages 4–5. Check the pinned API before calling it. Enforce privacy and permissions outside model prompts. Never weaken checks to obtain a pass.
- **Verification** — Run type checking, lint, relevant tests and the phase demonstration. Report actual commands, exit codes, changed files, failures and untested items. Include recovery steps and sanitized evidence. Stop at the phase boundary.

## Decisions to record before real project use

- **Workstation profile** — Record supported Windows build and hardware, chosen local model, measured latency and memory use. Select a disposable fixture before choosing a trusted pilot repository.
- **Distribution** — Record prerequisite versions, installer checksum, dependency licenses and signing status. Document install, rollback and data retention on uninstall. Test offline launch and restore from backup.

## Primary references   /   click to open

Source basis  /  JAVRIS Workstation Design and Development Plan, 23 Dec 2026, 11 pages, plus the architecture review. Recheck live documentation against the chosen release before implementation.

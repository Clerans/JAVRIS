# JAVRIS / Windows development kit 1.1
This is a starter repository. No Electron app or model is installed by this kit.

1. Extract into a new writable folder. Open Windows PowerShell 5.1 in the JAVRIS folder and inspect scripts/Preflight.ps1.
2. Run `.\scripts\Preflight.ps1`. This reads tool versions and local inventory. It writes reports/preflight.json. If scripts are blocked, follow your local policy or run the reviewed commands interactively.
3. Read MACHINE.md and reports/preflight.json. Missing models and offline services are separate from missing executables.
4. Open this folder in your chosen coding agent. Paste START_HERE.md. Use one writer and a separate reviewer. Review local reports for private information before sharing.
5. Run each phase in order. Use HANDOFF.md to record unresolved work. Do not put API keys in this repository.

The original specification is in docs/. The editable Markdown files carry its requirements. The UI mockup is on PDF page 13. The working folders are placeholders. Phase 0 must select and validate versions before packaging.

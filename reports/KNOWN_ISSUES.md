# Known issues

- Phase 0 is incomplete: OpenCode adapter, permissions, cancellation, disposable Git fixtures, packaged Electron test, automated comprehensive reports and independent QA remain outstanding.
- Network isolation and cloud provider gate are blocked; no global system security changes or cloud AI requests are authorized.
- `pnpm doctor` runs pnpm's own diagnostic, not this package's script. Use `pnpm run doctor` for the project diagnostic.
- Electron postinstall stalled and was interrupted. SQLite system Node in-memory write/read passed; Electron ABI and packaged operation are unverified.
- A proposed electron-builder dependency was rejected by pnpm's exotic subdependency policy. Select a compatible, reviewed alternative without silently relaxing the policy.
- Reports do not yet provide automated full evidence capture, comprehensive secret sanitization or a complete dependency license review.

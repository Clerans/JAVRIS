# Technology and code ownership

Start with a single pnpm application. Use strict TypeScript across the renderer, preload and main process. Keep privileged modules out of the renderer build.

- **Desktop shell** — Electron, electron-vite and React 19. Pin compatible versions in the lockfile. Confirm the bundled Node runtime and native module ABI in the packaged build.
- **Interface** — Tailwind CSS, shadcn/ui, Lucide, Zustand and resizable panels. Add React Router for navigable screens. Use a read-only diff component with large-file limits.
- **Local services** — SQLite via better-sqlite3 and Drizzle migrations. Use Zod contracts, a typed state machine and structured, redacted logs. Keep slow operations off the UI thread.
- **Repository tools** — Invoke a resolved Git executable with argument arrays. Wrap project commands in a separate controlled runner. Use a Windows process supervisor for descendants.
- **Quality and release** — Vitest, React Testing Library, Playwright, ESLint and Prettier. Build NSIS with electron-builder. Test the packaged binary on a clean Windows account.

## Source layout and dependency rules

- **src/main/engine** — Only this folder imports OpenCode bindings. Keep version mapping, session operations, event decoding and health checks here.
- **src/main/ services** — Split tasks, projects, git, execution, checks, security, router, usage, memory, recovery, db, secrets, logging and ipc by responsibility.
- **src/preload + shared** — Expose typed methods from preload. Shared schemas and event types must have no privileged side effects.
- **src/renderer + tests** — Group UI by feature. Keep fake engines, disposable Git fixtures, packaged smoke tests and failure simulations in tests/.

Defer Next.js, a standalone HTTP backend, Redis, Turborepo, Monaco and a second AI SDK. Revisit a dependency when a tested requirement needs it.

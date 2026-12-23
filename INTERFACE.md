# Workspace design

The review decision stays visible beside the activity log. This example shows a pending command and a blocked acceptance action. All names, model details and results are illustrative.

- **Working layout** — Keep navigation, activity and review resizable. Below 1100 px collapse navigation first, then move review to a tab. Keep Stop, privacy and check status visible at all widths.
- **Decision controls** — Open full command details before allowing. Expand the diff to a full-width view. Show every changed path, optional failures and the exact reason Accept is locked.
- **Accessible feedback** — Use text and icons with status colors. Provide visible focus, keyboard navigation, zoom support and concise screen reader announcements. Restore focus after closing dialogs.

Design targets  /  Inter for UI, JetBrains Mono for code, 8 px grid, 8–12 px radii. Verify contrast in both themes and usability at 100%, 150% and 200% Windows scaling.

# Screen and action contracts

Use one workspace for coding, permission decisions and verification. Open project settings and model management separately so configuration changes are deliberate.

- **Home and tasks** — Show recent repositories, active task, pending approvals, failures and interrupted sessions. Filter by project and status. First launch offers Add project and Run diagnostics.
- **Projects** — Resolve and verify the Git root. Select target, privacy, execution mode, setup and required checks. Preview excluded paths. Confirm the clean baseline before task creation.
- **Workspace** — Support prompt entry, progress, stop, retry and external editor launch. Show task branch and actual directory. Opening the original checkout must be a separate labelled action.
- **Changes** — List every path including deletions and binaries. Provide keyboard file navigation, expandable patches and export. Never hide truncated results. Explain when a candidate has become stale.
- **Models** — Test endpoints with synthetic input. Show selected route, model capabilities, failed health checks, allowance and cost. Warn before saving a change that allows external processing.
- **Memory** — Separate user preferences from project rules. Show what will enter the next prompt. Require explicit approval to promote generated suggestions into permanent instructions.
- **Settings** — Manage permissions, execution limits, theme, backups and retention. Offer diagnostics without source or credentials. Show when a setting requires a new session.

## Implementation palette

IPC surface  /  Expose named methods for project registration, task creation, status, events, stop, diff, checks, approval, acceptance and discard. Never expose generic filesystem, IPC or shell primitives.

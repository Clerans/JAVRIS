# Automatic development backups

Run from the JAVRIS repository in Windows PowerShell 5.1:

```powershell
.\scripts\AutoCheckpoint.ps1 -Action Start
.\scripts\AutoCheckpoint.ps1 -Action Status
.\scripts\AutoCheckpoint.ps1 -Action Stop
```

`Start` launches a hidden independent PowerShell process. It checks immediately, then every 60 seconds (long cycles never overlap). It survives the agent response cycle, but not sign-out or restart. Start it again for a new development session; stop it when development ends. No scheduled task or global security setting is changed. `Once` performs one synchronous cycle and also respects the lock and stop request.

State is stored outside the repository under `%LOCALAPPDATA%\JAVRIS\AutoCheckpoint\<repository-id>\status.json`. Status checks the live mutex, not just a potentially reused PID. Stop is cooperative; the current bounded Git operation finishes first. Git operations have a 45-second timeout and owned process-tree termination. No credentials or raw Git output are written to the state file.

Only the exact `Clerans` branch and `https://github.com/Clerans/JAVRIS.git` fetch/push URLs are accepted. Explicit pushes target only `refs/heads/Clerans`. There is no force push, merge, branch/tag deletion, credential prompting, or tag push. Git hooks are disabled for unattended operations. Network failures retain local commits for retry on the next cycle. If the fetched branch is not an ancestor of HEAD, the worker stops with `Diverged`; manually reconcile and restart it. A push race is rejected by Git's normal fast-forward rule and rechecked next cycle.

The worker refuses existing staged changes and active merge/rebase/cherry-pick operations. It snapshots changes into a private index, holds the real index lock, validates that snapshot, and atomically updates the branch only if HEAD is unchanged. It then synchronizes the normal index. Working files are never reset. Edits arriving after the snapshot remain for the next cycle. If the worker crashes with an index lock, inspect the state and active processes before any manual lock recovery.

Eligible changes are bounded text source/configuration/documentation files. Excluded paths, environment files (including `.env.example`), databases, sensitive logs, dependency folders, build outputs, binary/unrecognized types, symlinks, junctions, and possible credentials block the entire checkpoint. Every outgoing commit is inspected, so a secret added and deleted in successive commits still prevents a push. Ignored files are not staged. The scanner is conservative pattern screening, not a guarantee that arbitrary text contains no secrets; keep credentials outside the repository and review sensitive changes manually. False positives require manual review, not a bypass flag.

Checkpoint messages use Sri Lanka local time: `checkpoint: YYYY-MM-DD HH:mm:ss - automatic development backup (unvalidated)`. They may contain unfinished work. Validated milestones are separate meaningful commits made after the relevant checks; an automatic backup never signifies Phase 0 acceptance.

Test the utility without GitHub access:

```powershell
.\scripts\Test-AutoCheckpoint.ps1
```

The tests use local bare Git repositories outside OneDrive. Test destinations cannot be configured through the production utility CLI. Test fixtures are retained for inspection.

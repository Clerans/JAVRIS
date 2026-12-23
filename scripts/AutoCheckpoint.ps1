#requires -Version 5.1
[CmdletBinding()]
param(
    [ValidateSet('Start','Stop','Status','Run','Once')][string]$Action = 'Status',
    [string]$Repository = ''
)
$ErrorActionPreference = 'Stop'
if (-not $Repository) { $Repository = Split-Path -Parent $PSScriptRoot }
$script:Repo = [IO.Path]::GetFullPath($Repository)
$script:ExpectedRemote = 'https://github.com/Clerans/JAVRIS.git'
$sha = [Security.Cryptography.SHA256]::Create()
$id = ([BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($script:Repo.ToLowerInvariant())))).Replace('-','').Substring(0,20)
$sha.Dispose()
$script:StateRoot = Join-Path $env:LOCALAPPDATA "JAVRIS\AutoCheckpoint\$id"
[IO.Directory]::CreateDirectory($script:StateRoot) | Out-Null
$script:StopFile = Join-Path $script:StateRoot 'stop'
$script:StateFile = Join-Path $script:StateRoot 'status.json'
$script:Git = (Get-Command git.exe -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source

function Invoke-Git([string[]]$Arguments, [switch]$AllowFailure) {
    # Arguments are passed to git, never evaluated as shell text. Hooks are disabled.
    $start = New-Object Diagnostics.ProcessStartInfo
    $start.FileName = $script:Git
    $start.WorkingDirectory = $script:Repo
    $start.UseShellExecute = $false
    $start.CreateNoWindow = $true
    $start.RedirectStandardOutput = $true
    $start.RedirectStandardError = $true
    $start.StandardOutputEncoding = [Text.Encoding]::UTF8
    $start.EnvironmentVariables['GIT_TERMINAL_PROMPT'] = '0'
    $start.EnvironmentVariables['GCM_INTERACTIVE'] = 'Never'
    $all = @('-c','core.hooksPath=NUL','-c','core.quotePath=false') + $Arguments
    $start.Arguments = (($all | ForEach-Object { '"' + [regex]::Replace([regex]::Replace($_, '(\\*)"', '$1$1\"'), '(\\+)$', '$1$1') + '"' }) -join ' ')
    $process = New-Object Diagnostics.Process
    $process.StartInfo = $start
    [void]$process.Start()
    $stdout = $process.StandardOutput.ReadToEndAsync()
    $stderr = $process.StandardError.ReadToEndAsync()
    if (-not $process.WaitForExit(45000)) {
        & "$env:SystemRoot\System32\taskkill.exe" /PID $process.Id /T /F 2>$null | Out-Null
        throw 'Git operation timed out; push will be retried.'
    }
    $output = $stdout.Result
    $code = $process.ExitCode
    $process.Dispose()
    if ($code -ne 0 -and -not $AllowFailure) { throw 'Git operation failed; inspect repository manually. No raw Git output is logged.' }
    return @{ Output = $output; Code = $code }
}
function Git-Text([string[]]$Arguments) { return (Invoke-Git $Arguments).Output.Trim() }
function Write-State([string]$State, [string]$Detail) {
    $data = @{ state=$State; detail=$Detail; pid=$PID; timestamp=[DateTimeOffset]::Now.ToString('o'); intervalSeconds=60 }
    $temp = Join-Path $script:StateRoot "status-$PID.tmp"
    [IO.File]::WriteAllText($temp, ($data | ConvertTo-Json), [Text.UTF8Encoding]::new($false))
    Move-Item -LiteralPath $temp -Destination $script:StateFile -Force
}
function Assert-Repository {
    if ((Git-Text @('rev-parse','--show-toplevel')).Replace('/','\').TrimEnd('\') -ine $script:Repo.TrimEnd('\')) { throw 'Repository root mismatch.' }
    if ((Git-Text @('branch','--show-current')) -cne 'Clerans') { throw 'Active branch is not Clerans.' }
    foreach ($argsList in @(@('remote','get-url','--all','origin'), @('remote','get-url','--push','--all','origin'))) {
        if ((Git-Text $argsList) -cne $script:ExpectedRemote) { throw 'Origin URL does not match the authorized repository.' }
    }
    foreach ($operation in @('MERGE_HEAD','CHERRY_PICK_HEAD','REVERT_HEAD','rebase-merge','rebase-apply','BISECT_START')) {
        $path = Git-Text @('rev-parse','--git-path',$operation)
        if (-not [IO.Path]::IsPathRooted($path)) { $path = Join-Path $script:Repo $path }
        if (Test-Path -LiteralPath $path) { throw 'A Git operation is in progress.' }
    }
}
function Assert-Path([string]$Path) {
    if ($Path -match '(^|/)(\.env[^/]*|node_modules|dist|build|release|coverage|\.git|logs?|secrets?|credentials?)(/|$)' -or
        $Path -match '(?i)\.(db|sqlite\w*|log|pem|key|pfx|p12|exe|dll|zip|7z|msi|dmp)(-|$|\.)' -or
        $Path -match '[\x00-\x1f]' -or $Path -match '(^|/)\.\.?(/|$)') { throw 'Excluded file detected; checkpoint withheld. Review changes manually.' }
    if ($Path -notmatch '(?i)\.(ts|tsx|js|cjs|mjs|json|md|txt|yaml|yml|ps1|css|html|csv)$' -and
        $Path -notin @('.gitignore','.gitattributes','.npmrc')) { throw 'Unreviewed file type detected; checkpoint withheld.' }
}
function Assert-Content([string]$Content) {
    if ($Content.Length -gt 2000000 -or $Content.Contains([string][char]0)) { throw 'Oversized or binary content requires manual review.' }
    $patterns = @(
        '-----BEGIN [A-Z ]*PRIVATE KEY-----',
        '(?i)\b(?:gh[pousr]_[a-z0-9]{20,}|github_pat_[a-z0-9_]{20,}|sk-[a-z0-9_-]{20,}|AKIA[A-Z0-9]{16})',
        '(?im)^\s*["'']?(?:api[_-]?key|access[_-]?token|client[_-]?secret|password)["'']?\s*[:=]\s*["'']?[a-z0-9/+_=.-]{12,}',
        '(?i)https?://[^\s/@:]+:[^\s/@]+@'
    )
    foreach ($pattern in $patterns) { if ($Content -match $pattern) { throw 'Possible credential detected; checkpoint withheld. No matching content is logged.' } }
}
function Assert-TreeChanges([string]$Base, [string]$Tree) {
    $paths = (Invoke-Git @('diff','--name-only','--no-renames','-z',$Base,$Tree,'--')).Output.Split([char]0) | Where-Object { $_ }
    foreach ($path in $paths) {
        Assert-Path $path
        $entry = Git-Text @('ls-tree',$Tree,'--',$path)
        if (-not $entry) { continue }
        if ($entry -notmatch '^100(644|755) blob ([a-f0-9]+)\t') { throw 'Symlink or submodule requires manual review.' }
        $blob = $Matches[2]
        if ([long](Git-Text @('cat-file','-s',$blob)) -gt 2000000) { throw 'Large blob requires manual review.' }
        Assert-Content (Invoke-Git @('cat-file','blob',$blob)).Output
    }
}
function Invoke-Checkpoint {
    Assert-Repository
    # Fetch exact authorized URL/ref. A failed fetch prevents commits and pushes until the next cycle.
    [void](Invoke-Git @('fetch','--no-tags','--no-recurse-submodules',$script:ExpectedRemote,'refs/heads/Clerans'))
    $remote = Git-Text @('rev-parse','FETCH_HEAD')
    $head = Git-Text @('rev-parse','HEAD')
    if ((Git-Text @('diff','--cached','--name-only'))) { throw 'User-staged changes exist; automatic checkpoint withheld.' }
    $ancestor = Invoke-Git @('merge-base','--is-ancestor',$remote,$head) -AllowFailure
    if ($ancestor.Code -ne 0) { Write-State 'Diverged' 'Remote is not an ancestor. Automatic pushing stopped; manual reconciliation required.'; return $false }
    # Review every outgoing commit, including files removed in later commits.
    $commits = (Git-Text @('rev-list','--reverse',"$remote..$head")) -split '\r?\n' | Where-Object { $_ }
    foreach ($commit in $commits) { Assert-TreeChanges "$commit^" $commit }
    $indexPath = Join-Path $script:StateRoot "index-$PID"
    $normalIndex = Git-Text @('rev-parse','--git-path','index')
    if (-not [IO.Path]::IsPathRooted($normalIndex)) { $normalIndex = Join-Path $script:Repo $normalIndex }
    $indexLockPath = $normalIndex + '.lock'
    $indexLock = [IO.File]::Open($indexLockPath, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::None)
    $committed = $false
    $previousIndex = $env:GIT_INDEX_FILE
    try {
        if ((Git-Text @('diff','--cached','--name-only'))) { throw 'Index changed before lock; checkpoint withheld.' }
        $env:GIT_INDEX_FILE = $indexPath
        [void](Invoke-Git @('read-tree',$head))
        # A private index leaves the user's staged changes untouched.
        $paths = @((Invoke-Git @('ls-files','-m','-d','-o','--exclude-standard','-z')).Output.Split([char]0) | Where-Object { $_ } | Select-Object -Unique)
        if ($paths.Count -gt 0) {
            foreach ($path in $paths) {
                Assert-Path $path
                $cursor = Join-Path $script:Repo $path
                while ($cursor -and $cursor -ine $script:Repo) {
                    if (Test-Path -LiteralPath $cursor) {
                        if ((Get-Item -LiteralPath $cursor -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Reparse point requires manual review.' }
                    }
                    $cursor = Split-Path -Parent $cursor
                }
            }
            foreach ($path in $paths) { [void](Invoke-Git @('add','--', $path)) }
            $tree = Git-Text @('write-tree')
            Assert-TreeChanges $head $tree
            if ($tree -ne (Git-Text @('rev-parse',"$head^{tree}"))) {
                Assert-Repository
                $stamp = [TimeZoneInfo]::ConvertTimeBySystemTimeZoneId([DateTime]::UtcNow,'Sri Lanka Standard Time').ToString('yyyy-MM-dd HH:mm:ss')
                $message = "checkpoint: $stamp - automatic development backup (unvalidated)"
                $commit = Git-Text @('commit-tree',$tree,'-p',$head,'-m',$message)
                # Compare-and-swap prevents overwriting another writer's commit.
                [void](Invoke-Git @('update-ref','-m',$message,'refs/heads/Clerans',$commit,$head))
                $head = $commit
                $committed = $true
            }
        }
    } finally {
        $env:GIT_INDEX_FILE = $previousIndex
        if ($committed) {
            $bytes = [IO.File]::ReadAllBytes($indexPath)
            $indexLock.Write($bytes,0,$bytes.Length)
            $indexLock.Flush()
        }
        $indexLock.Dispose()
        if ($committed) { Move-Item -LiteralPath $indexLockPath -Destination $normalIndex -Force }
        else { Remove-Item -LiteralPath $indexLockPath }
        if (Test-Path -LiteralPath $indexPath) { Remove-Item -LiteralPath $indexPath }
    }
    Assert-Repository
    if ((Git-Text @('rev-parse','HEAD')) -ne $head) { throw 'HEAD changed during checkpoint; retry next cycle.' }
    if ($head -ne $remote) {
        # Explicit normal push: never force, merge, delete, or push main.
        [void](Invoke-Git @('push','--no-verify','--no-follow-tags','--recurse-submodules=no',$script:ExpectedRemote,"${head}:refs/heads/Clerans"))
        Write-State 'Running' 'Checkpoint/pending commits pushed to origin/Clerans; not a validated milestone.'
    } else { Write-State 'Running' 'No eligible changes or pending push.' }
    return $true
}

$mutex = New-Object Threading.Mutex($false, "Local\JAVRIS-AutoCheckpoint-$id")
if ($Action -eq 'Stop') {
    [IO.File]::WriteAllText($script:StopFile,'stop')
    Write-Output 'Stop requested. The worker finishes its current bounded Git operation before exiting.'
    $mutex.Dispose(); return
}
if ($Action -eq 'Status') {
    $free = $false
    try { $free = $mutex.WaitOne(0) } catch [Threading.AbandonedMutexException] { $free = $true }
    if ($free) { $mutex.ReleaseMutex(); Write-Output 'Worker: stopped' } else { Write-Output 'Worker: running' }
    if (Test-Path -LiteralPath $script:StateFile) { Get-Content -LiteralPath $script:StateFile }
    $mutex.Dispose(); return
}
if ($Action -eq 'Start') {
    $free = $false
    try { $free = $mutex.WaitOne(0) } catch [Threading.AbandonedMutexException] { $free = $true }
    if (-not $free) { Write-Output 'Already running.'; $mutex.Dispose(); return }
    Assert-Repository
    if (Test-Path -LiteralPath $script:StopFile) { Remove-Item -LiteralPath $script:StopFile }
    $mutex.ReleaseMutex(); $mutex.Dispose()
    $arguments = '-NoProfile -NonInteractive -File "{0}" -Action Run -Repository "{1}"' -f $PSCommandPath,$script:Repo
    $worker = Start-Process -FilePath "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" -ArgumentList $arguments -WindowStyle Hidden -PassThru
    Write-Output "Worker launched (PID $($worker.Id)); use -Action Status to verify."
    return
}
$owned = $false
try {
    try { $owned = $mutex.WaitOne(0) } catch [Threading.AbandonedMutexException] { $owned = $true }
    if (-not $owned) { throw 'Another checkpoint worker owns the lock.' }
    do {
        $cycleStart = [DateTime]::UtcNow
        if (Test-Path -LiteralPath $script:StopFile) { break }
        try { if (-not (Invoke-Checkpoint)) { return } }
        catch { Write-State 'Blocked' $_.Exception.Message }
        if ($Action -eq 'Once') { break }
        while (([DateTime]::UtcNow - $cycleStart).TotalSeconds -lt 60) {
            if (Test-Path -LiteralPath $script:StopFile) { break }
            Start-Sleep -Seconds 1
        }
    } while (-not (Test-Path -LiteralPath $script:StopFile))
    if (Test-Path -LiteralPath $script:StopFile) { Write-State 'Stopped' 'Stopped by user request.' }
} finally { if ($owned) { $mutex.ReleaseMutex() }; $mutex.Dispose() }

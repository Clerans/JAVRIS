#requires -Version 5.1
$ErrorActionPreference = 'Stop'
$source = Join-Path $PSScriptRoot 'AutoCheckpoint.ps1'
$testRoot = Join-Path $env:LOCALAPPDATA ('JAVRIS\CheckpointTests\' + [Guid]::NewGuid().ToString('N'))
$repo = Join-Path $testRoot 'work'
$remote = Join-Path $testRoot 'remote.git'
[IO.Directory]::CreateDirectory($repo) | Out-Null
function Native-Git([string[]]$GitArgs) {
    & git.exe @GitArgs 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Fixture Git setup failed.' }
}
Native-Git @('init','--bare','--quiet',$remote)
Native-Git @('init','--quiet','-b','Clerans',$repo)
Native-Git @('-C',$repo,'config','user.name','Synthetic Test')
Native-Git @('-C',$repo,'config','user.email','test@example.invalid')
[IO.File]::WriteAllText((Join-Path $repo 'README.md'),'fixture')
Native-Git @('-C',$repo,'add','README.md')
Native-Git @('-C',$repo,'commit','--quiet','-m','fixture baseline')
Native-Git @('-C',$repo,'remote','add','origin',$remote)
Native-Git @('-C',$repo,'push','--quiet','origin','Clerans')
# Load only implementation functions, not the worker entry point. No test destination is exposed by the utility CLI.
$implementation = ([IO.File]::ReadAllText($source) -split '\$mutex = New-Object Threading.Mutex',2)[0]
. ([ScriptBlock]::Create($implementation)) -Repository $repo
$script:ExpectedRemote = $remote
$count = 0
function Check([bool]$Condition,[string]$Name) {
    if (-not $Condition) { throw "FAIL: $Name" }
    $script:count++; Write-Output "PASS: $Name"
}
[IO.File]::WriteAllText((Join-Path $repo 'change.md'),'safe synthetic change')
[void](Invoke-Checkpoint)
Check ((Git-Text @('status','--porcelain')) -eq '') 'checkpoint leaves normal index clean'
$head = Git-Text @('rev-parse','HEAD')
Check ((Git-Text @('log','-1','--format=%s')) -match '^checkpoint: \d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2} - ') 'timestamp and checkpoint label'
Check ((Git-Text @('ls-remote',$remote,'refs/heads/Clerans')).StartsWith($head)) 'normal push reaches authorized branch'
[void](Invoke-Checkpoint)
Check ((Git-Text @('rev-parse','HEAD')) -eq $head) 'no changes produce no commit'
[IO.File]::WriteAllText((Join-Path $repo '.env'),'synthetic fixture')
$refused = $false
try { [void](Invoke-Checkpoint) } catch { $refused = $true }
Check $refused 'environment files block checkpoint'
Remove-Item -LiteralPath (Join-Path $repo '.env')
[IO.File]::WriteAllText((Join-Path $repo 'secret.txt'), ('gh' + 'p_' + ('a' * 30)))
$refused = $false
try { [void](Invoke-Checkpoint) } catch { $refused = $true }
Check $refused 'synthetic credential blocks checkpoint'
Remove-Item -LiteralPath (Join-Path $repo 'secret.txt')
[IO.File]::WriteAllText((Join-Path $repo 'staged.md'),'staged fixture')
Native-Git @('-C',$repo,'add','staged.md')
$refused = $false
try { [void](Invoke-Checkpoint) } catch { $refused = $true }
Check ($refused -and (Git-Text @('diff','--cached','--name-only')) -eq 'staged.md') 'existing staging is preserved'
Native-Git @('-C',$repo,'commit','--quiet','-m','synthetic staged change')
[void](Invoke-Checkpoint)
$saved = $script:ExpectedRemote
$script:ExpectedRemote = 'https://example.invalid/wrong.git'
$refused = $false
try { Assert-Repository } catch { $refused = $true }
Check $refused 'wrong remote is refused'
$script:ExpectedRemote = $saved
Native-Git @('-C',$repo,'switch','--quiet','-c','other')
$refused = $false
try { Assert-Repository } catch { $refused = $true }
Check $refused 'wrong branch is refused'
Native-Git @('-C',$repo,'switch','--quiet','Clerans')
$testMutex = New-Object Threading.Mutex($false, "Local\JAVRIS-AutoCheckpoint-$id")
[void]$testMutex.WaitOne(0)
try {
    $psi = New-Object Diagnostics.ProcessStartInfo
    $psi.FileName = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
    $psi.Arguments = '-NoProfile -NonInteractive -File "{0}" -Action Once -Repository "{1}"' -f $source,$repo
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardError = $true
    $psi.RedirectStandardOutput = $true
    $child = [Diagnostics.Process]::Start($psi)
    $errorText = $child.StandardError.ReadToEnd()
    [void]$child.WaitForExit(10000)
    Check ($child.ExitCode -ne 0 -and $errorText.Contains('Another checkpoint worker owns the lock')) 'overlapping worker is refused'
    $child.Dispose()
} finally { $testMutex.ReleaseMutex(); $testMutex.Dispose() }
$second = Join-Path $testRoot 'second'
Native-Git @('clone','--quiet','--branch','Clerans',$remote,$second)
Native-Git @('-C',$second,'config','user.name','Synthetic Test')
Native-Git @('-C',$second,'config','user.email','test@example.invalid')
[IO.File]::WriteAllText((Join-Path $second 'remote.md'),'remote change')
Native-Git @('-C',$second,'add','remote.md')
Native-Git @('-C',$second,'commit','--quiet','-m','remote advances')
Native-Git @('-C',$second,'push','--quiet','origin','Clerans')
Check (-not (Invoke-Checkpoint)) 'remote advance stops automatic pushing'
Write-Output "$count tests passed. Disposable fixtures retained outside OneDrive."

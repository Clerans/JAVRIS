# Windows PowerShell 5.1. Runs installed tools. Use only with a trusted local Ollama endpoint.
$ErrorActionPreference = 'Stop'
$folder = Join-Path (Split-Path -Parent $PSScriptRoot) 'reports'
New-Item -ItemType Directory -Force -Path $folder | Out-Null
$results = foreach ($tool in 'node','npm','pnpm','git','opencode','ollama') {
    $app = Get-Command $tool -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    $status = 'Missing'
    $version = ''
    if ($app) {
        try {
            $version = (& $app.Source --version | Out-String).Trim()
            if ($LASTEXITCODE -eq 0) { $status = 'Responded' } else { $status = 'Check failed' }
        } catch { $status = 'Check failed' }
    }
    [pscustomobject]@{ Tool=$tool; Status=$status; Version=$version }
}
$os = Get-CimInstance Win32_OperatingSystem
$disk = Get-PSDrive -Name $env:SystemDrive.TrimEnd(':')
$inventory = 'Not checked'
if ((-not $env:OLLAMA_HOST) -and (Get-Command ollama.exe -ErrorAction SilentlyContinue)) {
    try {
        $inventory = (& ollama.exe list | Out-String).Trim()
        if ($LASTEXITCODE -ne 0) { $inventory = 'List failed' }
    } catch { $inventory = 'List failed' }
}
$report = [ordered]@{
    Timestamp = (Get-Date).ToString('o')
    Windows = $os.Caption
    AvailableRAMGiB = [math]::Round($os.FreePhysicalMemory / 1MB, 2)
    SystemDriveFreeGiB = [math]::Round($disk.Free / 1GB, 2)
    Tools = @($results)
    OllamaInventory = $inventory
    IntegrationTests = 'Not run'
}
$json = $report | ConvertTo-Json -Depth 5
$json | Set-Content -Encoding UTF8 -LiteralPath (Join-Path $folder 'preflight.json')
$json

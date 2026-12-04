[CmdletBinding()]
param(
    [string]$AccountId,
    [switch]$All,
    [switch]$List,
    [switch]$Configure,
    [ValidateRange(0, 120)][int]$DelaySeconds = -1
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$AppRoot = Join-Path $env:APPDATA 'IdleOnManager'
$ConfigPath = Join-Path $AppRoot 'config.json'
$LogPath = Join-Path $AppRoot 'launcher.log'
$DefaultConfig = [ordered]@{
    executablePath = ''
    launchDelaySeconds = 5
    accounts = @(
        [ordered]@{ id = 'account-1'; name = 'Main Account'; profilePath = '%APPDATA%\IdleOn-Account1' }
        [ordered]@{ id = 'account-2'; name = 'Second Account'; profilePath = '%APPDATA%\IdleOn-Account2' }
    )
}
function Write-Log {
    param([string]$Message, [string]$Level = 'INFO')
    $line = '{0} [{1}] {2}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Level, $Message
    Add-Content -LiteralPath $LogPath -Value $line -Encoding UTF8
}
function Initialize-Config {
    if (-not (Test-Path -LiteralPath $AppRoot)) { New-Item -ItemType Directory -Path $AppRoot -Force | Out-Null }
    if (-not (Test-Path -LiteralPath $ConfigPath)) {
        $DefaultConfig | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $ConfigPath -Encoding UTF8
        Write-Host "Created starter configuration: $ConfigPath" -ForegroundColor Green
    }
}
function Read-Config {
    $config = Get-Content -LiteralPath $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ([string]::IsNullOrWhiteSpace([string]$config.executablePath)) { throw "Set executablePath in $ConfigPath to the full path of LegendsOfIdleon.exe." }
    $exe = [Environment]::ExpandEnvironmentVariables([string]$config.executablePath)
    if (-not (Test-Path -LiteralPath $exe -PathType Leaf)) { throw "Game executable was not found: $exe" }
    if (-not $config.accounts -or @($config.accounts).Count -eq 0) { throw 'No accounts are configured. Add at least one account to config.json.' }
    return @{ Data = $config; Executable = (Resolve-Path -LiteralPath $exe).Path }
}
function Get-RunningProfileProcess {
    param([string]$ProfilePath)
    $processes = Get-CimInstance Win32_Process -Filter "Name='LegendsOfIdleon.exe'" -ErrorAction SilentlyContinue
    return @($processes | Where-Object {
        $_.CommandLine -and $_.CommandLine.IndexOf($ProfilePath, [StringComparison]::OrdinalIgnoreCase) -ge 0
    })
}
try {
    Initialize-Config
    if ($Configure) {
        Start-Process -FilePath 'notepad.exe' -ArgumentList ('"{0}"' -f $ConfigPath)
        exit 0
    }
    $loaded = Read-Config
    $config = $loaded.Data
    $exe = $loaded.Executable
    $accounts = @($config.accounts)
    if ($List) { $accounts | Select-Object id, name, profilePath | Format-Table -AutoSize; exit 0 }
    $delay = if ($DelaySeconds -ge 0) { $DelaySeconds } else { [int]$config.launchDelaySeconds }
    if ($delay -lt 0 -or $delay -gt 120) { throw 'launchDelaySeconds must be between 0 and 120.' }
    if ($All) { $selected = $accounts }
    elseif ($AccountId) {
        $selected = @($accounts | Where-Object { $_.id -eq $AccountId })
        if ($selected.Count -eq 0) { throw "Unknown account id '$AccountId'. Use -List to see configured accounts." }
    } else {
        Write-Host 'IdleOn Multi-Account Manager - Phase 1 launcher'
        Write-Host "Config: $ConfigPath"
        Write-Host 'Use -Configure to edit settings, -List to show accounts, -AccountId <id> or -All to launch.'
        exit 0
    }
    $index = 0
    foreach ($account in $selected) {
        $index++
        if ([string]::IsNullOrWhiteSpace([string]$account.id) -or [string]::IsNullOrWhiteSpace([string]$account.profilePath)) { throw 'Every account needs a non-empty id and profilePath.' }
        $profile = [Environment]::ExpandEnvironmentVariables([string]$account.profilePath)
        if (-not [IO.Path]::IsPathRooted($profile)) { throw "Profile path for '$($account.name)' must be absolute." }
        if (-not (Test-Path -LiteralPath $profile)) { New-Item -ItemType Directory -Path $profile -Force | Out-Null }
        $alreadyRunning = @(Get-RunningProfileProcess -ProfilePath $profile)
        if ($alreadyRunning.Count -gt 0) {
            Write-Log "Skipped '$($account.name)' because its profile is already running (PID $($alreadyRunning[0].ProcessId))." 'WARN'
            Write-Host "Already running: $($account.name)" -ForegroundColor Yellow
            continue
        }
        $argument = '--user-data-dir="{0}"' -f $profile
        $process = Start-Process -FilePath $exe -ArgumentList $argument -PassThru
        Write-Log "Launched '$($account.name)' (id=$($account.id), pid=$($process.Id), profile=$profile)."
        Write-Host "Launched: $($account.name) (PID $($process.Id))" -ForegroundColor Green
        if ($index -lt $selected.Count -and $delay -gt 0) { Start-Sleep -Seconds $delay }
    }
}
catch {
    try { Write-Log $_.Exception.Message 'ERROR' } catch {}
    Write-Error $_.Exception.Message
    exit 1
}

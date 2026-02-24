param(
    [ValidateSet('good','bad')]
    [string]$FileType = 'good'
)

$configPath = Join-Path $PSScriptRoot 'config.ps1'
if (-not (Test-Path $configPath)) {
    throw "Missing config.ps1. Copy config.ps1.example to config.ps1 and update values."
}
. $configPath

Write-Host "[run] starting demo with file type: $FileType"

& (Join-Path $PSScriptRoot 'upload_sftp.ps1') -FileType $FileType
if ($LASTEXITCODE -ne 0) {
    throw "upload step failed"
}

if ($FileType -eq 'bad') {
    Write-Host '[run] bad file submitted. stopping after upload (expect error path in IWHI).'
    exit 0
}

Write-Host '[run] polling APIC orders endpoint for expected customer...'
$success = $false
for ($i = 1; $i -le $Config.MaxPollAttempts; $i++) {
    & (Join-Path $PSScriptRoot 'verify_api.ps1')
    $code = $LASTEXITCODE
    if ($code -eq 0) {
        $success = $true
        break
    }
    Start-Sleep -Seconds $Config.PollSeconds
}

if (-not $success) {
    Write-Warning '[run] order not found via API in polling window.'
}

& (Join-Path $PSScriptRoot 'verify_db.ps1')
Write-Host '[run] demo completed.'

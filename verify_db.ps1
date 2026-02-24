$configPath = Join-Path $PSScriptRoot 'config.ps1'
if (-not (Test-Path $configPath)) {
    throw "Missing config.ps1. Copy config.ps1.example to config.ps1 and update values."
}
. $configPath

if (-not $Config.MySqlEnabled) {
    Write-Host '[db] MySqlEnabled is false. skipping.'
    exit 0
}

if (-not (Test-Path $Config.MySqlExePath)) {
    throw "mysql executable not found: $($Config.MySqlExePath)"
}

$pwdArg = if ([string]::IsNullOrEmpty($Config.MySqlPassword)) { '' } else { "-p$($Config.MySqlPassword)" }
$sql = "USE $($Config.MySqlDatabase); SELECT id, customer_name, status, total_amount FROM orders ORDER BY id DESC LIMIT 5;"

& $Config.MySqlExePath -u $Config.MySqlUser $pwdArg -e $sql
if ($LASTEXITCODE -ne 0) {
    throw "mysql query failed with exit code $LASTEXITCODE"
}

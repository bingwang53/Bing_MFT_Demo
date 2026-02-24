param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('good','bad')]
    [string]$FileType
)

$configPath = Join-Path $PSScriptRoot 'config.ps1'
if (-not (Test-Path $configPath)) {
    throw "Missing config.ps1. Copy config.ps1.example to config.ps1 and update values."
}
. $configPath

if (-not $Config) {
    throw "Config object not loaded."
}

$filePath = if ($FileType -eq 'good') { $Config.GoodPoFile } else { $Config.BadPoFile }
if (-not (Test-Path $filePath)) {
    throw "Input file not found: $filePath"
}

Write-Host "[upload] file type: $FileType"
Write-Host "[upload] source: $filePath"

if ($Config.UseLocalDropFolder) {
    if (-not (Test-Path $Config.LocalDropFolder)) {
        throw "LocalDropFolder does not exist: $($Config.LocalDropFolder)"
    }
    $dest = Join-Path $Config.LocalDropFolder (Split-Path $filePath -Leaf)
    Copy-Item -Path $filePath -Destination $dest -Force
    Write-Host "[upload] copied to local drop folder: $dest"
    exit 0
}

if (-not $Config.UseWinSCP) {
    throw "No upload mode enabled. Set UseWinSCP or UseLocalDropFolder in config.ps1"
}

if (-not (Test-Path $Config.WinScpPath)) {
    throw "WinSCP.com not found: $($Config.WinScpPath)"
}

$hostKeyOpt = if ([string]::IsNullOrWhiteSpace($Config.SftpHostKey)) { '-hostkey=*' } else { "-hostkey=`"$($Config.SftpHostKey)`"" }

$tempScript = Join-Path $env:TEMP ('winscp_mft_' + [guid]::NewGuid().ToString('N') + '.txt')
@(
    "open sftp://$($Config.SftpUser):$($Config.SftpPassword)@$($Config.SftpHost):$($Config.SftpPort) $hostKeyOpt",
    "put `"$filePath`" `"$($Config.SftpRemoteInDir)/`"",
    "exit"
) | Set-Content -Path $tempScript

try {
    & $Config.WinScpPath "/script=$tempScript"
    if ($LASTEXITCODE -ne 0) {
        throw "WinSCP upload failed with exit code $LASTEXITCODE"
    }
    Write-Host "[upload] uploaded to SFTP: $($Config.SftpRemoteInDir)"
}
finally {
    Remove-Item -Path $tempScript -Force -ErrorAction SilentlyContinue
}

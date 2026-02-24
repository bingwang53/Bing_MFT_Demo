param(
    [string]$CustomerName
)

$configPath = Join-Path $PSScriptRoot 'config.ps1'
if (-not (Test-Path $configPath)) {
    throw "Missing config.ps1. Copy config.ps1.example to config.ps1 and update values."
}
. $configPath

$customer = if ($CustomerName) { $CustomerName } else { $Config.VerifyCustomerName }
if ([string]::IsNullOrWhiteSpace($Config.OrdersApiUrl)) {
    throw "OrdersApiUrl is empty in config.ps1"
}

$headers = @{}
if (-not [string]::IsNullOrWhiteSpace($Config.ApiClientId)) {
    $headers['x-ibm-client-id'] = $Config.ApiClientId
}
if (-not [string]::IsNullOrWhiteSpace($Config.ApiClientSecret)) {
    $headers['x-ibm-client-secret'] = $Config.ApiClientSecret
}

$sep = if ($Config.OrdersApiUrl -like '*?*') { '&' } else { '?' }
$url = "$($Config.OrdersApiUrl)$sep" + 'customer_name=' + [uri]::EscapeDataString($customer)

$response = Invoke-RestMethod -Method GET -Uri $url -Headers $headers -ContentType 'application/json'

if ($null -eq $response) {
    Write-Host '[api] no response'
    exit 1
}

$count = @($response).Count
Write-Host "[api] matching orders: $count"
if ($count -gt 0) {
    $latest = @($response)[0]
    Write-Host ('[api] latest order id: ' + $latest.id)
    Write-Host ('[api] status: ' + $latest.status)
    Write-Host ('[api] total: ' + $latest.total)
    exit 0
}

exit 2

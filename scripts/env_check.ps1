param(
    [switch]$Strict
)

$projectRoot = Split-Path -Parent $PSScriptRoot
$envFile = Join-Path $projectRoot ".env"
$exampleFile = Join-Path $projectRoot ".env.example"

if (-not (Test-Path $envFile)) {
    Write-Host "[Env] No se encontró Proyecto/.env." -ForegroundColor Yellow
    if (Test-Path $exampleFile) {
        Write-Host "[Env] Copia Proyecto/.env.example a Proyecto/.env y completa tus credenciales." -ForegroundColor Yellow
    }
    if ($Strict) {
        exit 1
    }
    return $null
}

$expectedKeys = @(
    "MONGODB_URI",
    "TMDB_API_KEY",
    "BREVO_API_KEY",
    "BREVO_SENDER_EMAIL",
    "APP_SECRET_PEPPER"
)

$values = @{}
foreach ($line in Get-Content $envFile) {
    $trimmed = $line.Trim()
    if ([string]::IsNullOrWhiteSpace($trimmed) -or $trimmed.StartsWith("#")) {
        continue
    }
    $eqIndex = $trimmed.IndexOf("=")
    if ($eqIndex -gt 0) {
        $k = $trimmed.Substring(0, $eqIndex).Trim()
        $v = $trimmed.Substring($eqIndex + 1).Trim().Trim('"').Trim("'")
        $values[$k] = $v
    }
}

$missing = @()
foreach ($k in $expectedKeys) {
    if (-not $values.ContainsKey($k) -or [string]::IsNullOrWhiteSpace($values[$k])) {
        $missing += $k
    }
}

if ($missing.Count -gt 0) {
    Write-Host "[Env] Variables vacías en .env: $($missing -join ', ')" -ForegroundColor Yellow
    Write-Host "[Env] La app funcionará en modo offline/simulación para los servicios sin credenciales." -ForegroundColor DarkYellow
} else {
    Write-Host "[Env] Todas las variables principales están configuradas en .env." -ForegroundColor Green
}

return $envFile

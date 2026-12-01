$ErrorActionPreference = "Stop"
$projectRoot = Split-Path -Parent $PSScriptRoot
$envFile = & (Join-Path $PSScriptRoot "env_check.ps1") -Strict

Push-Location $projectRoot
try {
    flutter run --dart-define-from-file="$envFile" @args
} finally {
    Pop-Location
}

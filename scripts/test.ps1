param(
    [switch]$WithEnv,
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$FlutterArgs
)

$ErrorActionPreference = "Stop"
$projectRoot = Split-Path -Parent $PSScriptRoot

Push-Location $projectRoot
try {
    if ($WithEnv) {
        $envFile = & (Join-Path $PSScriptRoot "env_check.ps1") -Strict
        flutter test --dart-define-from-file="$envFile" @FlutterArgs
    } else {
        flutter test @FlutterArgs
    }
} finally {
    Pop-Location
}

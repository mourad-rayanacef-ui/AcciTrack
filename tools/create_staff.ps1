# tools/create_staff.ps1
# Creates staff test accounts in the Firebase Emulator Suite

$ErrorActionPreference = "Stop"

if (-not $env:FIREBASE_AUTH_EMULATOR_HOST) {
    $env:FIREBASE_AUTH_EMULATOR_HOST = "localhost:9099"
}
if (-not $env:FIRESTORE_EMULATOR_HOST) {
    $env:FIRESTORE_EMULATOR_HOST = "localhost:8085"
}

Write-Host "Creating staff test accounts against Firebase Emulator..." -ForegroundColor Cyan

$scriptPath = Join-Path $PSScriptRoot "create_staff.ts"
node --experimental-strip-types $scriptPath

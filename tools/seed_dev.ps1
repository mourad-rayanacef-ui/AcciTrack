# PowerShell helper script to seed dev reference data and accounts into the Firebase Emulator
param (
    [string]$AuthHost = "localhost:9099",
    [string]$FirestoreHost = "localhost:8085"
)

$env:FIREBASE_AUTH_EMULATOR_HOST = $AuthHost
$env:FIRESTORE_EMULATOR_HOST = $FirestoreHost

Write-Host "Seeding reference data and test accounts against Firebase Emulator..." -ForegroundColor Cyan
Write-Host "  Auth Host:      $env:FIREBASE_AUTH_EMULATOR_HOST"
Write-Host "  Firestore Host: $env:FIRESTORE_EMULATOR_HOST"

$scriptPath = Join-Path $PSScriptRoot "seed_dev.ts"
node --experimental-strip-types $scriptPath

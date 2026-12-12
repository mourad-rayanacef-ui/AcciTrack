# tools/emulator_reverse.ps1
# Reverse ports so an Android phone or emulator can reach the Firebase emulator suite on host localhost

$ports = @(9099, 8085, 8080, 9000, 9199, 5001, 4000)

Write-Host "Reversing emulator ports via adb..." -ForegroundColor Cyan
foreach ($port in $ports) {
    adb reverse "tcp:$port" "tcp:$port"
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  Port $port reversed successfully" -ForegroundColor Green
    } else {
        Write-Warning "  Failed to reverse port $port. Is an Android device or emulator connected?"
    }
}
Write-Host "Port reverse configuration completed." -ForegroundColor Cyan

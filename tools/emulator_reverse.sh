#!/usr/bin/env bash
# tools/emulator_reverse.sh
# Reverse ports so an Android phone or emulator can reach the Firebase emulator suite on host localhost

PORTS=(9099 8080 9000 9199 5001 4000)

echo "Reversing emulator ports via adb..."
for port in "${PORTS[@]}"; do
    if adb reverse "tcp:$port" "tcp:$port"; then
        echo "  Port $port reversed successfully"
    else
        echo "  Warning: Failed to reverse port $port. Is an Android device or emulator connected?"
    fi
done
echo "Port reverse configuration completed."

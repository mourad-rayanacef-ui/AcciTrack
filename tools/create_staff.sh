#!/usr/bin/env bash
# tools/create_staff.sh
# Creates staff test accounts in the Firebase Emulator Suite

set -e

export FIREBASE_AUTH_EMULATOR_HOST="${FIREBASE_AUTH_EMULATOR_HOST:-localhost:9099}"
export FIRESTORE_EMULATOR_HOST="${FIRESTORE_EMULATOR_HOST:-localhost:8080}"

echo "Creating staff test accounts against Firebase Emulator..."
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
node --experimental-strip-types "$SCRIPT_DIR/create_staff.ts"

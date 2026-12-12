#!/usr/bin/env bash
# Decision D3: photos only from the in-app camera.
set -euo pipefail
cd "$(dirname "$0")/.."
if grep -RInE 'image_picker|file_picker|ImageSource\.gallery|FilePicker|pickImage|pickMultiImage|pickMedia' lib pubspec.yaml; then
  echo "Gallery or file picking is forbidden (decision D3)."; exit 1
fi
echo "no-gallery check passed"

#!/usr/bin/env bash
# Build the Flutter web app and serve it using Python http.server
# This is useful to test the built static files and for static deploying.
set -euo pipefail

PORT=${1:-8080}
HOST=${2:-0.0.0.0}

echo "Building Flutter web..."
flutter pub get
flutter build web --release
echo "Starting static server for build/web on ${HOST}:${PORT} (using python http.server)..."
python3 -m http.server ${PORT} --directory build/web

#!/usr/bin/env bash
# Serve the Flutter app using the web-server device.
# Exposes it on 0.0.0.0:8080 which is suitable for Codespaces port forwarding.
set -euo pipefail

PORT=${1:-8080}
HOST=${2:-0.0.0.0}

echo "Starting Flutter web server on ${HOST}:${PORT}..."
flutter pub get
flutter run -d web-server --web-port=${PORT} --web-hostname=${HOST}

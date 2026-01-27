#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

# Start (or recreate) using docker compose
docker compose up -d

echo "Open WebUI should be at: http://localhost:8080"
docker compose ps


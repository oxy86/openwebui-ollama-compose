#!/usr/bin/env bash
set -euo pipefail

VOLUME="ollama-webui_webui-data"

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 /path/to/webui_db_YYYYMMDD_HHMMSS.tar.gz" >&2
  exit 1
fi

BACKUP="$1"
[[ -f "$BACKUP" ]] || { echo "Backup not found: $BACKUP" >&2; exit 1; }

echo "Stopping Open WebUI (if running)..."
docker stop open-webui >/dev/null 2>&1 || true
docker rm open-webui >/dev/null 2>&1 || true

echo "Restoring webui.db into volume '$VOLUME' from: $BACKUP"
docker run --rm \
  -v "${VOLUME}:/data" \
  -v "$(dirname "$BACKUP"):/backup" \
  alpine:latest \
  sh -lc "cd /data && tar -xzf /backup/$(basename "$BACKUP")"

echo "Done. Start Open WebUI with: ./start-openwebui.sh"


#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

CONTAINER="open-webui"
VOLUME="ollama-webui_webui-data"
BACKUP_DIR="${HOME}/openwebui_backups"

log(){ printf "\n[%s] %s\n" "$(date '+%F %T')" "$*"; }

backup_db() {
  mkdir -p "$BACKUP_DIR"
  local ts out
  ts="$(date '+%Y%m%d_%H%M%S')"
  out="${BACKUP_DIR}/webui_db_${ts}.tar.gz"

  log "Backing up webui.db from volume '$VOLUME' to: $out"
  docker run --rm \
    -v "${VOLUME}:/data:ro" \
    -v "${BACKUP_DIR}:/backup" \
    alpine:latest \
    sh -lc "cd /data && tar -czf /backup/$(basename "$out") webui.db"
}

stop_remove_container_if_exists() {
  if docker ps -a --format '{{.Names}}' | grep -qx "$CONTAINER"; then
    log "Stopping existing container '$CONTAINER'..."
    docker stop "$CONTAINER" >/dev/null 2>&1 || true
    log "Removing existing container '$CONTAINER'..."
    docker rm "$CONTAINER" >/dev/null 2>&1 || true
  else
    log "No existing container named '$CONTAINER' found."
  fi
}

log "Backup before update..."
backup_db

log "Pulling latest Open WebUI image..."
docker compose pull

stop_remove_container_if_exists

log "Starting container via docker compose..."
docker compose up -d

log "Done."
docker compose ps
echo "Open WebUI: http://localhost:8080"


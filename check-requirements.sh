#!/usr/bin/env bash
set -euo pipefail

ok(){ echo "[OK]  $*"; }
warn(){ echo "[WARN] $*"; }
fail(){ echo "[FAIL] $*"; exit 1; }

# Docker
command -v docker >/dev/null || fail "docker not found"
docker info >/dev/null 2>&1 || fail "docker daemon not reachable (is Docker running?)"
ok "Docker is installed and daemon is reachable"

# Compose
docker compose version >/dev/null 2>&1 || fail "'docker compose' not available (install Docker Compose v2)"
ok "Docker Compose is available"

# Ollama
if curl -fsS http://127.0.0.1:11434/api/tags >/dev/null 2>&1; then
  ok "Ollama reachable at http://127.0.0.1:11434"
else
  warn "Ollama not reachable at http://127.0.0.1:11434 (start it: 'systemctl --user start ollama' or 'ollama serve')"
fi

# NVIDIA runtime (since your compose uses runtime: nvidia)
# This checks that the NVIDIA runtime is configured and usable.
if docker run --rm --gpus all nvidia/cuda:12.3.2-base-ubuntu22.04 nvidia-smi >/dev/null 2>&1; then
  ok "NVIDIA GPU is accessible inside Docker (--gpus all works)"
else
  warn "NVIDIA GPU not accessible in Docker. Check nvidia-container-toolkit + Docker config. (Your Open WebUI may still run, but GPU features may not.)"
fi

# Data volume
if docker volume inspect ollama-webui_webui-data >/dev/null 2>&1; then
  ok "External volume 'ollama-webui_webui-data' exists (chats persist)"
else
  warn "External volume 'ollama-webui_webui-data' not found. If you start now, you'll get a fresh instance (no chats)."
  echo "      If this is a new machine, restore the volume or import your webui.db backup."
fi

echo
echo "Done."


#!/usr/bin/env bash
set -uo pipefail

LOG_FILE="/workspace/runpod.log"
exec > >(tee -a "$LOG_FILE") 2>&1
set -x
export PYTHONUNBUFFERED=1

echo "=== Boot $(date -u '+%Y-%m-%d %H:%M:%S UTC') ==="

COMFY_DIR="/workspace/comfy"
MARKER="${COMFY_DIR}/.setup_done"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Record which commit of the scripts was cloned (the clone itself runs before logging starts)
git -C "$(dirname "$SCRIPT_DIR")" log -1 --format='%D %h %ci %s'

if [ ! -f "$MARKER" ]; then
  if bash "${SCRIPT_DIR}/setup.sh"; then
    touch "$MARKER"
  else
    echo "ERROR: Setup failed. Keeping container alive for debugging."
    exec sleep infinity
  fi
else
  echo "ComfyUI already set up, skipping setup."
fi

comfy --workspace="$COMFY_DIR" launch -- --listen 0.0.0.0 --port 8188
echo "ComfyUI exited with code $?. Keeping container alive for debugging."
exec sleep infinity

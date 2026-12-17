#!/usr/bin/env bash
set -euo pipefail
set -x

export COMFY_DIR="/workspace/comfy"
export MODELS_DIR="${COMFY_DIR}/models"
export WORKFLOW_DIR="${COMFY_DIR}/user/default/workflows"
export MODEL_FAMILY="${MODEL_FAMILY:-minimax}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

hf_download() {
  local repo="$1"
  local file="$2"
  local dest_dir="$3"
  local expected_bytes="${4:-0}"
  local dest="${dest_dir}/$(basename "$file")"
  local url="https://huggingface.co/${repo}/resolve/main/${file}"

  mkdir -p "$dest_dir"

  if [ -f "$dest" ] && [ "$expected_bytes" -gt 0 ]; then
    local actual_bytes
    actual_bytes="$(stat -c%s "$dest" 2>/dev/null || echo 0)"
    if [ "$actual_bytes" -eq "$expected_bytes" ]; then
      echo "Already downloaded: ${dest}"
      return 0
    fi
  fi

  echo "Downloading ${url} -> ${dest}"
  # Tracing off: xtrace would write the Hugging Face token to the log
  set +x
  local auth_args=()
  if [ -n "${HF_TOKEN:-}" ]; then
    auth_args=(-H "Authorization: Bearer ${HF_TOKEN}")
  fi
  curl -fSL -C - "${auth_args[@]}" "$url" -o "$dest"
  set -x
}

echo "Deploying ${MODEL_FAMILY}"

pip install comfy-cli --no-warn-script-location
comfy --workspace="${COMFY_DIR}" --skip-prompt install --nvidia --skip-torch-or-directml --fast-deps

NODES_FILE="${REPO_ROOT}/customnodes.txt"
if [ -f "$NODES_FILE" ]; then
  NODES=()
  while IFS= read -r line || [ -n "$line" ]; do
    line="${line%$'\r'}"
    line="${line#"${line%%[![:space:]]*}"}"
    [ -z "$line" ] || [[ "$line" == \#* ]] && continue
    NODES+=("$line")
  done < "$NODES_FILE"

  if [ "${#NODES[@]}" -gt 0 ]; then
    comfy --workspace="${COMFY_DIR}" node install --uv-compile --exit-on-fail "${NODES[@]}"
  fi
fi

if [ -f "${REPO_ROOT}/config/rgthree_config.json" ] && [ -d "${COMFY_DIR}/custom_nodes/rgthree-comfy" ]; then
  cp "${REPO_ROOT}/config/rgthree_config.json" "${COMFY_DIR}/custom_nodes/rgthree-comfy/"
fi

mkdir -p "${MODELS_DIR}/diffusion_models"
mkdir -p "${MODELS_DIR}/text_encoders"
mkdir -p "${MODELS_DIR}/checkpoints"
mkdir -p "${MODELS_DIR}/unet"
mkdir -p "${MODELS_DIR}/clip"
mkdir -p "${MODELS_DIR}/vae"
mkdir -p "${MODELS_DIR}/loras"
mkdir -p "${WORKFLOW_DIR}"

MODULE_PATH="${SCRIPT_DIR}/modules/${MODEL_FAMILY}.sh"
if [ -f "$MODULE_PATH" ]; then
  echo "Loading module: ${MODULE_PATH}"
  source "$MODULE_PATH"
  if declare -F install_models >/dev/null; then
    install_models
  fi
else
  echo "ERROR: Module not found at ${MODULE_PATH}"
  exit 1
fi

echo "Setup Complete! Launching ComfyUI."

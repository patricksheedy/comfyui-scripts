#!/usr/bin/env bash
set -e

export COMFY_DIR="/workspace/comfy"
export MODELS_DIR="${COMFY_DIR}/models"
export WORKFLOW_DIR="${COMFY_DIR}/user/default/workflows"
export MODEL_FAMILY="${MODEL_FAMILY:-moss}"

GITHUB_RAW="https://raw.githubusercontent.com/patricksheedy/comfyui-cloud-configs/main"

echo "Deploying ${MODEL_FAMILY}"

if [ ! -d "${COMFY_DIR}/.git" ]; then
  git clone https://github.com/comfyanonymous/ComfyUI.git "${COMFY_DIR}"
fi

cd "${COMFY_DIR}"
git fetch origin master
git reset --hard origin/master
pip install -r requirements.txt --no-warn-script-location

mkdir -p "${MODELS_DIR}/diffusion_models"
mkdir -p "${MODELS_DIR}/text_encoders"
mkdir -p "${MODELS_DIR}/checkpoints"
mkdir -p "${MODELS_DIR}/unet"
mkdir -p "${MODELS_DIR}/clip"
mkdir -p "${MODELS_DIR}/vae"
mkdir -p "${MODELS_DIR}/loras"
mkdir -p "${WORKFLOW_DIR}"

# 3. Resolve Execution Mode (Local Mount vs Remote GitHub)
LOCAL_MODULE_PATH="/host_files/cloud/modules/${MODEL_FAMILY}.sh"
REMOTE_MODULE_URL="${GITHUB_RAW}/modules/${MODEL_FAMILY}.sh"

if [ -f "$LOCAL_MODULE_PATH" ]; then
  echo ">>> [LOCAL MODE] Detected mounted module at: ${LOCAL_MODULE_PATH}"
  source "$LOCAL_MODULE_PATH"
else
  echo ">>> [REMOTE MODE] Fetching module from GitHub: ${REMOTE_MODULE_URL}"
  if curl --output /dev/null --silent --head --fail "$REMOTE_MODULE_URL"; then
    source <(curl -sL "$REMOTE_MODULE_URL")
  else
    echo "ERROR: Module '${MODEL_FAMILY}' could not be found locally or at ${REMOTE_MODULE_URL}"
    exit 1
  fi
fi

echo "Setup Complete! Launching ComfyUI."

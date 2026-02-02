#!/usr/bin/env bash
set -euo pipefail

PORT="${PORT:-8000}"

COMFY_DIR="/workspace/ComfyUI"
MODEL_DIR="$COMFY_DIR/models"
CKPT_DIR="$MODEL_DIR/checkpoints"
LORA_DIR="$MODEL_DIR/loras"

mkdir -p "$CKPT_DIR" "$LORA_DIR"

# --------------------
# Hugging Face auth header (for gated models)
# --------------------
AUTH_HEADER=()
if [[ -n "${HF_TOKEN:-}" ]]; then
  AUTH_HEADER=(-H "Authorization: Bearer ${HF_TOKEN}")
fi

download() {
  local url="$1"
  local out="$2"
  if [[ -f "$out" ]]; then
    echo "Already exists: $out"
    return
  fi
  echo "Downloading -> $out"
  curl -fL --retry 10 --retry-delay 2 --connect-timeout 20 \
    -C - "${AUTH_HEADER[@]}" \
    -o "${out}.partial" "$url"
  mv "${out}.partial" "$out"
}

# --------------------
# SDXL base checkpoint
# --------------------
SDXL_URL="${MODEL_URL:-https://huggingface.co/stabilityai/stable-diffusion-xl-base-1.0/resolve/main/sd_xl_base_1.0.safetensors?download=true}"
SDXL_PATH="$CKPT_DIR/sd_xl_base_1.0.safetensors"
download "$SDXL_URL" "$SDXL_PATH"

# --------------------
# Your LoRA (model repo)
# --------------------
LORA_URL="${LORA_URL:-https://huggingface.co/sheko007/bimbonails/resolve/main/bimbonails_sdxl_lora.safetensors?download=true}"
LORA_PATH="$LORA_DIR/bimbonails_sdxl_lora.safetensors"
download "$LORA_URL" "$LORA_PATH"

echo "Models ready:"
ls -lh "$CKPT_DIR" || true
ls -lh "$LORA_DIR" || true

# --------------------
# Start ComfyUI
# --------------------
cd "$COMFY_DIR"
echo "Starting ComfyUI on port $PORT ..."
python3 main.py --listen 0.0.0.0 --port "$PORT"

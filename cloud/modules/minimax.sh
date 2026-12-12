#!/usr/bin/env bash
# label: MiniMax H3 Character Swap
# description: SAM3 + MiniMax H3 multi-character swap. Tracks up to four people and replaces each masked subject with a reference character.
# download_gb: 54.4

install_models() {
  hf_download \
    "Comfy-Org/MiniMax-H3" \
    "diffusion_models/minimax_h3_ref2va_pruned_int8_convrot.safetensors" \
    "$MODELS_DIR/diffusion_models" \
    20970379616

  hf_download \
    "Comfy-Org/MiniMax-H3" \
    "text_encoders/qwen3vl_32b_minimax_h3_int8_convrot.safetensors" \
    "$MODELS_DIR/text_encoders" \
    27141342152

  hf_download \
    "Comfy-Org/MiniMax-H3" \
    "vae/minimax_h3_sol_vae_int8_convrot.safetensors" \
    "$MODELS_DIR/vae" \
    1988306504

  hf_download \
    "Comfy-Org/MiniMax-H3" \
    "vae/minimax_h3_audio_vae_fp32.safetensors" \
    "$MODELS_DIR/vae" \
    605254808

  hf_download \
    "Comfy-Org/sam3.1" \
    "checkpoints/sam3.1_multiplex_fp16.safetensors" \
    "$MODELS_DIR/checkpoints" \
    1745546848

  hf_download \
    "Comfy-Org/MiniMax-H3" \
    "loras/pika_h3_flex_ref2va_v1_bf16.safetensors" \
    "$MODELS_DIR/loras" \
    1956172304
}

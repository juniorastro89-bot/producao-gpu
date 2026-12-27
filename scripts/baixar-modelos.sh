#!/usr/bin/env bash
# Baixa os pesos do Wan2.2-S2V que ainda não existirem no disco.
# Idempotente: rodar de novo não baixa nada se os arquivos já estiverem lá
# (ex.: volume persistente do RunPod ou instância parada da Vast religada).
set -euo pipefail

COMFY="${COMFYUI_DIR:-/workspace/runpod-slim/ComfyUI}"
[ -d "$COMFY" ] || COMFY="$(find /workspace /opt -maxdepth 3 -type d -name ComfyUI 2>/dev/null | head -1)"
echo "[producao] ComfyUI em: $COMFY"

HF="https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main"
baixar() { # baixar <pasta> <arquivo>
  local destino="$COMFY/models/$1/$2"
  if [ -s "$destino" ]; then echo "[producao] já existe: $2"; return; fi
  mkdir -p "$(dirname "$destino")"
  echo "[producao] baixando $2 ..."
  curl -L --fail --retry 3 -o "$destino.parcial" "$HF/$1/$2"
  mv "$destino.parcial" "$destino"
}

baixar diffusion_models wan2.2_s2v_14B_fp8_scaled.safetensors
baixar text_encoders    umt5_xxl_fp8_e4m3fn_scaled.safetensors
baixar vae              wan_2.1_vae.safetensors
baixar audio_encoders   wav2vec2_large_english_fp16.safetensors

echo "[producao] modelos prontos."

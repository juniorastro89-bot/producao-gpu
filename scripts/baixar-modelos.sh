#!/usr/bin/env bash
# Baixa os pesos que ainda não existirem no disco: Wan2.2-S2V (existente)
# + LTX-2.5 distilled w4a8 (novo, 27/12/2026).
# Idempotente: arquivo com o tamanho exato esperado não baixa de novo;
# download interrompido retoma de onde parou (curl -C -).
# Seleção por variável de ambiente PRODUCAO_MODELOS (padrão: s2v,ltx):
#   PRODUCAO_MODELOS=ltx   -> só LTX-2.5 (~27,4 GB)
#   PRODUCAO_MODELOS=s2v   -> só Wan2.2-S2V (~24 GB)
#   PRODUCAO_MODELOS=s2v,ltx (padrão) -> tudo (~51 GB de disco)
set -euo pipefail

COMFY="${COMFYUI_DIR:-/workspace/runpod-slim/ComfyUI}"
[ -d "$COMFY" ] || COMFY="$(find /workspace /opt -maxdepth 3 -type d -name ComfyUI 2>/dev/null | head -1)"
echo "[producao] ComfyUI em: $COMFY"
MODELOS="${PRODUCAO_MODELOS:-s2v,ltx}"

# baixar <url> <pasta> <arquivo> [bytes_esperados]
baixar() {
  local url="$1" destino="$COMFY/models/$2/$3" esperado="${4:-0}"
  if [ -s "$destino" ]; then
    if [ "$esperado" = "0" ] || [ "$(stat -c%s "$destino")" = "$esperado" ]; then
      echo "[producao] já existe: $3"; return
    fi
    echo "[producao] tamanho divergente, baixando de novo: $3"
  fi
  mkdir -p "$(dirname "$destino")"
  echo "[producao] baixando $3 ..."
  curl -L --fail --retry 5 --retry-delay 5 -C - -o "$destino.parcial" "$url"
  if [ "$esperado" != "0" ] && [ "$(stat -c%s "$destino.parcial")" != "$esperado" ]; then
    echo "[producao] ERRO: $3 com tamanho inesperado; mantido .parcial para retomada." >&2
    return 1
  fi
  mv "$destino.parcial" "$destino"
}

if [[ ",$MODELOS," == *",s2v,"* ]]; then
  HF="https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main"
  baixar "$HF/diffusion_models/wan2.2_s2v_14B_fp8_scaled.safetensors" diffusion_models wan2.2_s2v_14B_fp8_scaled.safetensors
  baixar "$HF/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors"    text_encoders    umt5_xxl_fp8_e4m3fn_scaled.safetensors
  baixar "$HF/vae/wan_2.1_vae.safetensors"                             vae              wan_2.1_vae.safetensors
  baixar "$HF/audio_encoders/wav2vec2_large_english_fp16.safetensors"  audio_encoders   wav2vec2_large_english_fp16.safetensors
fi

if [[ ",$MODELOS," == *",ltx,"* ]]; then
  # LTX-2.5 distilled quantizado w4a8 (derivado declarado, licença LTX-2.x
  # Community; text encoder Gemma 4 sob Apache 2.0). Sem custom nodes:
  # carrega nos loaders nativos do ComfyUI >= 2026-10-19 (> 0.42.0).
  W4A8="https://huggingface.co/neuregex/LTX-2.5-w4a8-comfy/resolve/main"
  baixar "$W4A8/diffusion_models/ltx-2.5-22b-distilled-transformer-w4a8.safetensors" \
         diffusion_models ltx-2.5-22b-distilled-transformer-w4a8.safetensors 12520363000
  baixar "$W4A8/text_encoders/gemma4-12b-with-proj-ltx-2.5-w4a8.safetensors" \
         text_encoders gemma4-12b-with-proj-ltx-2.5-w4a8.safetensors 10604341102
  # VAEs e upscaler oficiais são gated em Lightricks/LTX-2.5 (401 sem login);
  # mirror público declarado comfyicu/LTX-2.5, cópias sem alteração dos
  # arquivos oficiais, mesma licença LTX-2.x Community.
  MIRROR="https://huggingface.co/comfyicu/LTX-2.5/resolve/main"
  baixar "$MIRROR/vae/ltx-2.5-video-vae-bf16.safetensors" \
         vae ltx-2.5-video-vae-bf16.safetensors 1472223346
  baixar "$MIRROR/vae/ltx-2.5-video-vae-conv-bf16.safetensors" \
         vae ltx-2.5-video-vae-conv-bf16.safetensors 1452269922
  baixar "$MIRROR/vae/ltx-2.5-audio-vae-bf16.safetensors" \
         vae ltx-2.5-audio-vae-bf16.safetensors 364866540
  baixar "$MIRROR/latent_upscale_models/ltx-2.5-latent-spatial-upscaler-x2-bf16-1.0.safetensors" \
         latent_upscale_models ltx-2.5-latent-spatial-upscaler-x2-bf16-1.0.safetensors 995778752
fi

echo "[producao] modelos prontos ($MODELOS)."

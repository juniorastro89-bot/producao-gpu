#!/usr/bin/env bash
# Entrada da imagem: garante os modelos e entrega o processo ao ComfyUI.
# Se o template/host já tiver um comando próprio, ele é respeitado via "$@".
set -euo pipefail

/opt/producao/scripts/baixar-modelos.sh || echo "[producao] AVISO: download de modelos falhou; ComfyUI sobe mesmo assim para diagnóstico."

if [ "$#" -gt 0 ]; then
  exec "$@"
fi

COMFY="${COMFYUI_DIR:-/workspace/runpod-slim/ComfyUI}"
[ -d "$COMFY" ] || COMFY="$(find /workspace /opt -maxdepth 3 -type d -name ComfyUI 2>/dev/null | head -1)"
cd "$COMFY"
exec python main.py --listen 0.0.0.0 --port 8188

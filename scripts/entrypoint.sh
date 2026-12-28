#!/usr/bin/env bash
# Entrada da imagem: garante os modelos e entrega o processo ao ComfyUI.
# Se o template/host já tiver um comando próprio, ele é respeitado via "$@".
# Nunca encerra o container por falha de localização: segura o pod de pé
# para diagnóstico via SSH (correção 28/12/2026 — o container morreu
# depois do download porque o ComfyUI não estava no caminho esperado).
set -uo pipefail

/opt/producao/scripts/baixar-modelos.sh || echo "[producao] AVISO: download de modelos falhou; ComfyUI sobe mesmo assim para diagnóstico."

if [ "$#" -gt 0 ]; then
  exec "$@"
fi

COMFY="${COMFYUI_DIR:-}"
if [ -z "$COMFY" ] || [ ! -f "$COMFY/main.py" ]; then
  COMFY="$(find /workspace /opt /root /home -maxdepth 5 -type f -name main.py -path '*ComfyUI*' 2>/dev/null | head -1)"
  COMFY="${COMFY%/main.py}"
fi

if [ -z "$COMFY" ] || [ ! -f "$COMFY/main.py" ]; then
  echo "[producao] ERRO: ComfyUI nao encontrado. Pod segurado para diagnostico via SSH."
  echo "[producao] Candidatos:"; find / -maxdepth 4 -type d -iname '*comfy*' 2>/dev/null | head -20
  exec sleep infinity
fi

echo "[producao] ComfyUI em $COMFY"
cd "$COMFY" || exec sleep infinity
exec python main.py --listen 0.0.0.0 --port 8188

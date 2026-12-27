# Imagem enxuta de produção GPU (Wan2.2-S2V + VoxCPM2 via ComfyUI).
# Sem pesos de modelo dentro: eles baixam na inicialização (scripts/baixar-modelos.sh),
# para a imagem subir rápido em qualquer host (Vast, RunPod) sem pagar disco parado.
FROM runpod/comfyui:latest

# Ferramentas de download e o cliente do VoxCPM2 ficam na imagem; os pesos, não.
RUN pip install --no-cache-dir "huggingface_hub[cli]" voxcpm || true

COPY scripts/ /opt/producao/scripts/
RUN chmod +x /opt/producao/scripts/*.sh
COPY scripts/s2v.py /opt/producao/s2v.py

# Na subida: baixa os modelos que faltarem e só então entrega o ComfyUI.
ENTRYPOINT ["/opt/producao/scripts/entrypoint.sh"]

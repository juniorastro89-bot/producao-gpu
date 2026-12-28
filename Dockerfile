# Imagem enxuta de produção GPU (Wan2.2-S2V + VoxCPM2 + LTX-2.5 via ComfyUI).
# Sem pesos de modelo dentro: eles baixam na inicialização (scripts/baixar-modelos.sh),
# para a imagem subir rápido em qualquer host (Vast, RunPod) sem pagar disco parado.
#
# Base igual à atual do repo (runpod/comfyui:latest). O LTX-2.5 w4a8 exige
# ComfyUI de 2026-10-19 ou mais novo (> 0.42.0) e kernels int8 (RTX 30+);
# o template oficial usado no teste de 27/12/2026 foi ComfyUI 0.48 CUDA 13.2.
# Se um dia o :latest regredir, fixar aqui a tag CUDA 13.2 equivalente.
FROM runpod/comfyui:latest

# Ferramentas de download e o cliente do VoxCPM2 ficam na imagem; os pesos, não.
# LTX-2.5 não precisa de custom nodes: loaders nativos do ComfyUI.
RUN pip install --no-cache-dir "huggingface_hub[cli]" voxcpm || true

COPY scripts/ /opt/producao/scripts/
RUN chmod +x /opt/producao/scripts/*.sh
COPY scripts/s2v.py /opt/producao/s2v.py
COPY workflows/ /opt/producao/workflows/

# Quais modelos baixar na subida: s2v, ltx ou s2v,ltx (padrão).
# Sessão só de novelinha LTX: PRODUCAO_MODELOS=ltx economiza ~24 GB de download.
ENV PRODUCAO_MODELOS=s2v,ltx

# Na subida: baixa os modelos que faltarem e só então entrega o ComfyUI.
ENTRYPOINT ["/opt/producao/scripts/entrypoint.sh"]

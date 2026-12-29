# producao-gpu:motion  |  montagem dos episodios (motion), pronta para RunPod e Vast.ai
# Leve de proposito: nao traz modelos de video IA (esses ficam na producao-gpu:latest).
# Receita do Chrome e do FFmpeg igual a do Dockerfile oficial do HyperFrames 0.10.80.
# Debian 13 porque o raea exige glibc 2.39 ou mais nova.
FROM node:22.23.5-trixie-slim

SHELL ["/bin/bash","-euo","pipefail","-c"]

# Sistema: Chrome, video na placa NVIDIA (EGL/Vulkan), acesso remoto e Python
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl git unzip xz-utils rsync tmux openssh-server make build-essential \
      python3 python3-venv espeak-ng chromium \
      libgbm1 libnss3 libdrm2 libegl1 libgl1 libgles2 libvulkan1 libasound2t64 libfontconfig1 \
      fontconfig fonts-liberation fonts-noto-core fonts-noto-color-emoji fonts-dejavu-core \
 && rm -rf /var/lib/apt/lists/* && fc-cache -f

# FFmpeg fixo e conferido (mesma versao do HyperFrames)
RUN curl -fsSL -o /tmp/ff.tar.xz https://github.com/BtbN/FFmpeg-Builds/releases/download/autobuild-2026-08-31-13-27/ffmpeg-n8.1.2-50-g1a748fe2cd-linux64-gpl-8.1.tar.xz \
 && echo "c733b4b2951e5957e15505f788b2c65a7a41b6da4b289e295852cc38079b4d2b  /tmp/ff.tar.xz" | sha256sum -c - \
 && tar -xJf /tmp/ff.tar.xz -C /usr/local/bin --strip-components=2 --wildcards '*/bin/ffmpeg' '*/bin/ffprobe' && rm /tmp/ff.tar.xz

ENV PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true PUPPETEER_EXECUTABLE_PATH=/usr/bin/chromium CONTAINER=true \
    DO_NOT_TRACK=1 HF_HOME=/opt/modelos/hf TORCH_HOME=/opt/modelos/torch \
    NVIDIA_VISIBLE_DEVICES=all NVIDIA_DRIVER_CAPABILITIES=all \
    PATH=/opt/producao/bin:/root/.local/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

# HyperFrames (motor principal) + ffmpeg-skill
RUN npx --yes @puppeteer/browsers install chrome-headless-shell@158.0.8127.107 --path /opt/chrome \
 && ln -s "$(find /opt/chrome -name chrome-headless-shell -type f | head -1)" /usr/local/bin/chrome-headless-shell \
 && npm install -g hyperframes@0.10.80 ffmpeg-skill@5.5.2 && npm cache clean --force
ENV PRODUCER_HEADLESS_SHELL_PATH=/usr/local/bin/chrome-headless-shell

# Repositorios fixados num commit: o que foi testado hoje e o que roda amanha
RUN clonar(){ git init -q "/opt/repos/$1" && cd "/opt/repos/$1" && git fetch -q --depth 1 "https://github.com/$2" "$3" && git checkout -q FETCH_HEAD && rm -rf .git; }; \
    clonar hyperframes-community-skills heygen-com/hyperframes-community-skills ba7a0bb6d3567d124c51f6074625043bfe0b32eb; \
    clonar OpenMontage      OpenMontageInc/OpenMontage   cdf36a075870201b164c1d865c00dbf7243c9ac0; \
    clonar cinematic-skill  Moh4696/cinematic-skill      bf435561c6203f90f971300efe952b68b5ec3417; \
    clonar true-story-video EH-bitcoin/true-story-video  80d23ce60f2333afbfe858aa9a474c4d97ee22cb; \
    clonar rea-video        JuneYaooo/rea-video          fc2879f92e7392311aa312bbba2fe5c1a7c30362

# Ambientes Python separados, para uma ferramenta nao quebrar a outra
RUN curl -fsSL https://astral.sh/uv/install.sh | env UV_INSTALL_DIR=/usr/local/bin sh
# 1) voz e imagem: tempo exato de cada palavra (WhisperX) + profundidade (Depth Anything V2 Small, pelo transformers)
RUN uv venv -q /opt/venv/voz && uv pip install -q --no-cache --python /opt/venv/voz/bin/python \
      --index-strategy unsafe-best-match --extra-index-url https://download.pytorch.org/whl/cpu \
      torch==2.8.0+cpu torchaudio==2.8.0+cpu torchvision==0.23.0+cpu whisperx==3.8.6 pillow
# 2) skills de documentario e analise de referencias
RUN uv venv -q /opt/venv/skills && uv pip install -q --no-cache --python /opt/venv/skills/bin/python \
      -r /opt/repos/cinematic-skill/requirements.txt /opt/repos/rea-video
# 3) OpenMontage, com o Remotion que ele ja usa
RUN uv venv -q /opt/repos/OpenMontage/.venv && uv pip install -q --no-cache --python /opt/repos/OpenMontage/.venv/bin/python -r /opt/repos/OpenMontage/requirements.txt \
 && cd /opt/repos/OpenMontage/remotion-composer && npm install --no-audit --no-fund && npm cache clean --force

# raea: so para teste. Se o instalador falhar, a imagem continua valendo sem ele.
RUN curl -fsSL https://raea.io/install -o /tmp/raea.sh && (RAEA_PREFIX=/opt/raea sh /tmp/raea.sh || echo "AVISO: raea nao instalado"); rm -f /tmp/raea.sh

COPY motion/bin/ /opt/producao/bin/
COPY motion/teste/ /opt/producao/teste/
RUN chmod +x /opt/producao/bin/*

# Modelos pequenos ja dentro da imagem (licencas livres): nada a baixar quando a maquina sobe
RUN /opt/venv/voz/bin/python /opt/producao/bin/baixar_pequenos.py

# Quem entra por SSH nao herda o ENV do Docker: repetir aqui
RUN env | grep -E '^(PATH|PUPPETEER_|PRODUCER_|CONTAINER|DO_NOT_TRACK|HF_HOME|TORCH_HOME|NVIDIA_)' > /etc/environment \
 && sed 's/^/export /' /etc/environment > /etc/profile.d/producao.sh \
 && mkdir -p /run/sshd /workspace && rm -f /etc/ssh/ssh_host_*

WORKDIR /workspace
EXPOSE 22
CMD ["entrada"]

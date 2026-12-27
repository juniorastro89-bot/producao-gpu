# producao-gpu

Imagem Docker enxuta de produção de vídeo/voz (Wan2.2-S2V + VoxCPM2 via
ComfyUI), feita para subir pronta em qualquer GPU alugada — Vast.ai ou RunPod —
sem pagar disco parado e sem depender de host específico.

## Desenho

- **Imagem sem pesos de modelo**: só ambiente (ComfyUI, VoxCPM2, scripts).
  Publicada no registro do GitHub (GHCR), gratuito:
  `ghcr.io/juniorastro89-bot/producao-gpu:latest`
- **Modelos baixam na inicialização** (`scripts/baixar-modelos.sh`, idempotente):
  S2V FP8 (16,4 GB), UMT5 FP8, VAE e wav2vec2 — ~24 GB no total, da fonte
  oficial Comfy-Org no Hugging Face.
- Se o disco já tiver os modelos (volume persistente ou instância religada),
  nada baixa de novo.

## Uso

- **Vast.ai**: criar instância com a imagem acima, host verificado, filtrando
  GPU + preço de disco + banda juntos. UGC com foto/voz real só em datacenter
  verificado; novelinha fictícia pode ir em host verificado comum.
- **RunPod**: template customizado com a mesma imagem; network volume opcional
  só se o uso for semanal.

## Regras de custo

- Terminou, baixou os arquivos, **destruiu** a instância. Parada continua
  cobrando disco.
- Medir sempre custo por clipe de 15 s pronto (com download e banda), não US$/h.
- Nenhuma chave, senha ou arquivo pessoal dentro da imagem ou da máquina.

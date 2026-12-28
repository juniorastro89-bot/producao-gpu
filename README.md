# producao-gpu — atualização LTX-2.5 (27/12/2026)

Imagem Docker enxuta de produção de vídeo/voz (Wan2.2-S2V + VoxCPM2 +
**LTX-2.5 distilled** via ComfyUI), feita para subir pronta em qualquer GPU
alugada — Vast.ai ou RunPod — sem pagar disco parado e sem depender de host
específico. Publicada em `ghcr.io/juniorastro89-bot/producao-gpu:latest`.

## O que mudou nesta atualização

- **LTX-2.5 distilled w4a8** entrou no download de inicialização: vídeo +
  áudio nativo pt-BR numa passada só. Medido em 27/12/2026 numa RTX 4090:
  ~70,5 s por take de 10 s em 704×1280 (~US$ 0,02 de GPU por take).
- **Sem custom nodes**: os arquivos w4a8 carregam nos loaders nativos do
  ComfyUI (exige ComfyUI de 2026-10-19 ou mais novo, > 0.42.0; GPU RTX 30+).
- **Seleção de modelos** por `PRODUCAO_MODELOS`: `ltx` (~27,4 GB), `s2v`
  (~24 GB) ou `s2v,ltx` (padrão, ~51 GB de disco). Sessão só de LTX não
  baixa mais o S2V à toa.
- **Download com conferência de tamanho** e retomada (`curl -C -`): arquivo
  completo não baixa de novo; interrompido continua de onde parou.
- **Workflow de exemplo** em `workflows/ltx25-i2v-vertical-dialogo.json`
  (I2V vertical 704×1280, 10 s, diálogo pt-BR), adaptado do template oficial
  `video_ltx2_5_i2v` do Comfy-Org trocando os arquivos int8 pelos w4a8.
  Prompt enhancer desligado e apontado para o encoder já baixado, para não
  exigir o arquivo opcional de 4,84 GB.

## Arquivos LTX baixados na inicialização

| Arquivo | Pasta em `ComfyUI/models/` | Tamanho | Fonte |
|---|---|---:|---|
| `ltx-2.5-22b-distilled-transformer-w4a8.safetensors` | `diffusion_models/` | 12,52 GB | neuregex/LTX-2.5-w4a8-comfy |
| `gemma4-12b-with-proj-ltx-2.5-w4a8.safetensors` | `text_encoders/` | 10,60 GB | neuregex/LTX-2.5-w4a8-comfy |
| `ltx-2.5-video-vae-bf16.safetensors` | `vae/` | 1,47 GB | mirror comfyicu/LTX-2.5 |
| `ltx-2.5-video-vae-conv-bf16.safetensors` | `vae/` | 1,45 GB | mirror comfyicu/LTX-2.5 |
| `ltx-2.5-audio-vae-bf16.safetensors` | `vae/` | 0,36 GB | mirror comfyicu/LTX-2.5 |
| `ltx-2.5-latent-spatial-upscaler-x2-bf16-1.0.safetensors` | `latent_upscale_models/` | 1,00 GB | mirror comfyicu/LTX-2.5 |

Os VAEs/upscaler oficiais em `Lightricks/LTX-2.5` são gated (401 sem login e
aceite da licença); o mirror público acima guarda cópias sem alteração.
O workflow usa o VAE de vídeo bf16 (decoder de difusão, padrão do template);
o conv é o reserva mais leve/rápido se faltar VRAM no decode (rostos e texto
um pouco mais suaves, segundo a doc do ComfyUI).

## Licenças

- LTX-2.5 e derivados (incl. quantização w4a8): **LTX-2.x Community License**
  — uso livre abaixo de US$ 10 milhões de receita anual; acima disso exige
  licença comercial paga da Lightricks. Restrições de uso da licença valem.
- Text encoder Gemma 4 12B: **Apache License 2.0** (Google), com as camadas
  de projeção do LTX-2.5.
- Wan2.2-S2V: Apache 2.0. VoxCPM2: Apache 2.0.

## Uso

- **Vast.ai**: criar instância com a imagem acima, host verificado, filtrando
  GPU + preço de disco + banda juntos. UGC com foto/voz real só em datacenter
  verificado; novelinha fictícia pode ir em host verificado comum.
- **RunPod**: template customizado com a mesma imagem; network volume opcional
  só se o uso for semanal.
- Disco: reservar ≥ 60 GB para `s2v,ltx`, ≥ 35 GB para só `ltx`.

## Regras de custo

- Terminou, baixou os arquivos, **destruiu** a instância. Parada continua
  cobrando disco.
- Medir sempre custo por clipe pronto (com download e banda), não US$/h.
- Nenhuma chave, senha ou arquivo pessoal dentro da imagem ou da máquina.

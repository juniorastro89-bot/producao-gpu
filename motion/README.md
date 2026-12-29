# producao-gpu:motion

Imagem para montar os episódios do canal. Sobe em RunPod ou Vast.ai sem instalar nem baixar nada depois.
A imagem `:latest` (LTX, Wan e VoxCPM) continua igual e separada.

| Ferramenta | Uso | Licença |
|---|---|---|
| HyperFrames 0.10.80 | Montagem e render (motor principal) | Apache 2.0 |
| hyperframes-community-skills | Inclui o vox-explainer, de colagem | Apache 2.0 |
| WhisperX 3.8.6 | Tempo exato de cada palavra da narração | BSD-2 |
| Depth Anything V2 Small | Profundidade das pinturas (só o modelo Small é Apache) | Apache 2.0 |
| cinematic-skill | Mural de documentos e busca de imagens em domínio público | MIT |
| true-story-video | Documentário a partir de fontes primárias | MIT |
| ffmpeg-skill 5.5.2 | Edição e conferência do arquivo final | MIT |
| rea-video | Desmonta um vídeo de referência plano a plano | Apache 2.0 |
| OpenMontage + Remotion | Produção completa, para comparação | AGPL-3.0 / licença Remotion (grátis para pessoa física) |
| raea | Só teste de cenas 3D | FSL-1.1 |

## Comandos

- `testar`: confere tudo e diz se o Chrome está mesmo usando a placa
- `alinhar narracao.wav roteiro.txt palavras.json`
- `profundidade pintura.jpg`
- `renderizar pasta-do-projeto saida.mp4`

## Regras

- Nenhuma senha, chave ou arquivo pessoal dentro da imagem.
- Terminou e baixou o vídeo: **apagar a máquina**. Parada ela ainda cobra disco.
- Vast.ai: só máquina verificada, de preferência de datacenter. Modo SSH.

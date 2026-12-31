# Soco Extensor integrado ao HUD

Este pacote adiciona o ataque **Soco Extensor** ao projeto `jogodeluta` e inclui os caminhos Rojo necessários. Os arquivos de animação procedural e efeitos do pacote original foram mantidos.

## Instalação

1. Extraia este ZIP diretamente na raiz do repositório `jogodeluta`.
2. Atualize o repositório para receber a integração da hotbar já enviada à branch `ui/hud-reference-layout`:

   ```bash
   git pull origin ui/hud-reference-layout
   ```

3. Pare e inicie novamente `rojo serve`.
4. Reconecte o plugin Rojo no Roblox Studio e teste em Play.

## Controles

- **V**: segure para carregar o Soco Extensor e solte para disparar.
- **Y**: mesmo ataque no controle.
- **HUD / celular**: segure o slot **V — Soco Extensor** e solte para disparar.
- **F continua sendo Defesa**; não há mais conflito entre as duas ações.

## Caminhos Rojo

- `src/extensor/GolpeExtensor/` -> `ReplicatedStorage/GolpeExtensor`
- `src/extensor/ExtensorServidor.server.lua` -> `ServerScriptService/ExtensorServidor`
- `src/extensor/ExtensorCliente.client.lua` -> `StarterPlayer/StarterPlayerScripts/ExtensorCliente`

## O que a integração faz

- Coloca o Soco Extensor na terceira vaga da hotbar.
- Liga o botão do HUD ao mesmo fluxo de segurar/soltar usado pelo ataque.
- Mostra o cooldown de 6 segundos no slot.
- Mantém a barra própria de carga do golpe.
- Deixa o botão de toque do HUD como único botão mobile para esse ataque.

O `default.project.json` incluído já mapeia a pasta do Extensor. O `Extensor.rbxmx` original também está incluído como cópia manual; não é necessário inseri-lo no Studio quando estiver usando Rojo.

O README original recebido foi preservado em `LEIA-ME_EXTENSOR_ORIGINAL.md`.

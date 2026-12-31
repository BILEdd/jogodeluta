# Combo Extender — pacote organizado para Rojo

Este pacote foi organizado para ser extraído diretamente na raiz do repositório `jogodeluta`.

## O que foi preservado

Os cinco arquivos Luau/Lua vindos de `Extensor_codigo.zip` foram copiados sem qualquer
edição de conteúdo. O arquivo original `Extensor.rbxmx` também foi mantido byte por byte.

## Instalação

1. Faça uma cópia de segurança do seu `default.project.json`.
2. Extraia este ZIP diretamente na raiz do repositório.
3. O `default.project.json` incluído registra os novos caminhos do Extensor no Rojo.
4. Pare e inicie novamente `rojo serve` para carregar a configuração atualizada.
5. Reconecte o plugin Rojo no Roblox Studio e teste em Play.

## Caminhos Rojo

- `src/extensor/GolpeExtensor/` -> `ReplicatedStorage/GolpeExtensor`
- `src/extensor/ExtensorServidor.server.lua` -> `ServerScriptService/ExtensorServidor`
- `src/extensor/ExtensorCliente.client.lua` -> `StarterPlayer/StarterPlayerScripts/ExtensorCliente`

## Atenção

O projeto também contém o arquivo `Extensor.rbxmx` original como cópia de instalação manual.
Para esta instalação via Rojo, não é necessário inserir esse modelo manualmente no Studio,
pois os mesmos objetos são mapeados pelo `default.project.json`.

Leia `LEIA-ME_EXTENSOR_ORIGINAL.md` para ver a documentação original de controles,
fases e balanceamento.

Este pacote não altera a lógica de combate existente nem adapta o Extensor ao combo atual.
Ele apenas organiza os arquivos fornecidos e registra seus caminhos no projeto Rojo.

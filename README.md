# JogoDeLuta

Projeto Roblox organizado para desenvolvimento com Roblox Studio, VS Code, Rojo e Luau.

## Requisitos

- Roblox Studio
- Rojo instalado
- Plugin Rojo no Roblox Studio

## Sincronização

Na raiz do repositório, execute:

```bash
rojo serve
```

No Roblox Studio, abra o plugin Rojo e conecte ao servidor local.

## Estrutura

- `src/client`: controladores, interface, câmera e efeitos locais.
- `src/server`: serviços de combate, personagens e sistemas autoritativos.
- `src/shared`: módulos, configurações, tipos e definições compartilhadas.
- `assets`: referências e arquivos de arte do projeto.
- `docs`: documentação de design e implementação.

Scripts de combate que afetam o resultado da partida devem ser validados no servidor.

## Antes de programar

Antes de programar, leia:
- [CLAUDE.md](CLAUDE.md): arquitetura ativa, regras de implementação e testes.
- [docs/COMBAT_STANDARDIZATION.md](docs/COMBAT_STANDARDIZATION.md): padrão único de combate, Players e Dummys.
- [docs/PULSO_ASTRAL.md](docs/PULSO_ASTRAL.md) e [docs/GAME_DESIGN.md](docs/GAME_DESIGN.md): estilos e direção do jogo.

A branch consolidada de trabalho é integration/combate-unificado.

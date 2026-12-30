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

Leia [CLAUDE.md](CLAUDE.md): regras do projeto e como adicionar habilidades (há 2 vagas livres).

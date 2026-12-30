# Pulso Astral — primeiro estilo

## Instalar
1. Extraia o zip na raiz do repositório (só adiciona arquivos; nenhum existente é substituído).
2. `rojo serve` e conecte o plugin Rojo no Studio.
3. Em Game Settings > Avatar, use **R15**.
4. Aperte Play. Não é preciso publicar animações nem importar modelos para testar.

## Controles
| Tecla | Ação |
|---|---|
| G | Abrir seleção do estilo / guardar a luva |
| Q | Pulso (3 variações em sequência) |
| E (segurar e soltar) | Carga Astral |
| R | Nova Interior (especial com cutscene) |
| H | Painel de habilidades |
| C | Cutscene de demonstração |
| F (perto do dummy) | Reiniciar treino |
| Backspace / botão | Pular cutscene |

No celular, use os botões na tela. A qualidade começa em "Baixa" em aparelhos de toque.

## Habilidades
| Nome | Custo | Recarga | Alcance de registro |
|---|---|---|---|
| Pulso | 8 | 0,55 s | 18 studs, de frente |
| Carga Astral | 28 | 3 s | 30 studs, de frente |
| Nova Interior | 65 | 14 s | 40 studs, em área |

Energia máxima 100, recuperação de 9/s. Valores em `src/shared/Config/StyleConfig.luau`.
Não há dano, empurrão, ragdoll nem imobilização.

## Animações
| Nome | Duração | Poses-chave |
|---|---|---|
| Idle (loop) | 3,2 s | 5 |
| Equip | 3,0 s | 6 |
| Charge (segura a última pose) | 0,9 s | 3 |
| Release | 0,75 s | 4 |
| Pulse1 / Pulse2 / Pulse3 | 0,55 / 0,6 / 0,78 s | 4 cada |
| Recovery | 0,7 s | 3 |
| Special | 4,4 s | 8 |
| DummyIdle / DummyReact | 2,4 / 0,7 s | 3 / 4 |

O jogo toca as animações por código (`AnimationController`), interpolando os dados de `AnimationData.luau`
sobre `Motor6D`/`AnimationConstraint.Transform`. Para editar: `assets/blender/anim_spec.py` e depois
`python3 export_animations.py` (e `python3 check_anims.py` para conferir se a mão entra no corpo).

## Cutscenes
Despertar (primeiro equipar, ou botão "Rever despertar"), Demonstração (C) e Nova Interior (R).
Não travam o movimento, não se sobrepõem e devolvem a câmera ao pular, morrer ou terminar.

## Arquitetura
- `src/server/PulsoAstral.server.luau`: inicia arena, habilidades e dummy.
- `src/server/Services/`: `StyleService` (luva), `AbilityService` (validação, energia, recargas), `DummyService`, `ArenaService`.
- `src/client/PulsoAstral.client.luau` > `Controllers/StyleController` (entrada e sincronização), `AnimationController`, `CutsceneController`.
- `src/client/Effects/VFX.luau`; `src/client/UI/` (HUD, seleção, tema).
- `src/shared/`: configs, dados gerados, `Modules/GloveBuilder`, `Remotes/PulsoRemotes`.

O cliente só pede; o servidor decide e avisa todos. Efeitos e animações rodam em cada cliente.

**Dependências:** Roblox Studio, Rojo. Blender 4.x e Python (com numpy e Pillow; cairosvg não é necessário) só para regenerar assets.

## Arena e dummy
Criados por código ao iniciar. A arena muda a iluminação, adiciona um spawn e teleporta o jogador para ela.
Em um mapa seu, ajuste `Arena.Enabled`, `TeleportOnSpawn` e `AdjustLighting` em `StyleConfig`.

## Assets opcionais (manual)
- **Meshes do Blender no lugar das Parts:** importe `assets/models/LuvaAstral.fbx` pelo 3D Importer, mantendo as peças separadas e os nomes.
  Coloque o Model em `ReplicatedStorage > PulsoAstralAssets > LuvaAstral`. Confira a orientação depois de importar (não testado no Studio).
- `ComponentesAstrais.fbx`: peças extras para edição; o jogo gera os anéis e módulos por código.
- **Publicar animações:** `assets/animations/*.rbxmx` são KeyframeSequences. Só é necessário se quiser IDs de animação.
- **Figma:** arraste os SVGs de `assets/ui/` para um arquivo do Figma. Não foram publicados no Figma;
  componentes, variáveis e auto layout ainda precisam ser criados lá. A interface do jogo é feita por código.
- **Sons:** não incluídos.

## Regenerar (dentro de `assets/blender`)
```
blender -b -P build_assets.py
python3 export_animations.py
```

## Roteiro de teste
Feito fora do Studio: análise de tipos (luau-lsp), `rojo build`, renderização de poses e enquadramentos no Blender
e checagem de colisão das animações em um rig de blocos.

Falta testar no Studio (Play e Test > 2 jogadores):
- [ ] Output sem erros ao iniciar.
- [ ] Luva encaixada na mão direita, no seu avatar.
- [ ] Idle parado e andando.
- [ ] Q três vezes; E curto (cancela) e longo; R; recargas e energia.
- [ ] Dummy registra e reage; F reinicia.
- [ ] As três cutscenes, pulando e sem pular.
- [ ] Morrer durante carga e cutscene.
- [ ] Segundo jogador vê luva, animações e efeitos.
- [ ] Emulador de celular e qualidade Baixa.

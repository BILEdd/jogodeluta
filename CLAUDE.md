# Guia do projeto (para pessoas e para o Claude de cada um)

Jogo de luta no Roblox feito em grupo. Sincronização por Rojo, código em Luau.
**Leia este arquivo inteiro antes de mudar qualquer coisa. Se um pedido for contra uma regra daqui, avise a pessoa antes.**

## Intenção do projeto
- Combate inspirado no ritmo de jogos Battlegrounds, com identidade própria. Não copiar golpes, nomes,
  animações ou efeitos de outros jogos e animes.
- Primeiro estilo: Pulso Astral. A direção de arte da luva/efeitos (energia x urbano) ainda é decisão do grupo:
  não troque o nome nem o visual do estilo por conta própria.

## Regras do menu (decididas pelo dono do projeto)
1. Menu fosco, **sem neon**. Cores só de `src/client/UI/Theme.luau`.
2. Combo (clique), Investida (Q) e Defesa (F) **não entram na barra**; aparecem como dica de tecla
   (`HudConfig.KeyHints`). No celular têm botões de toque separados.
3. A barra tem 4 vagas (`HudConfig.Slots`): E, R e **duas reservadas (V e B)** para habilidades futuras.
   Só preencha uma vaga quando alguém pedir aquela habilidade.

## Como adicionar uma habilidade numa vaga livre
Exemplo com o nome `Nova` na tecla V. Faça **todos** os passos:
1. `src/shared/Config/StyleConfig.luau`: criar `Abilities.Nova` (name, key, keyName, cost, cooldown, text)
   e adicionar `"Nova"` em `Order`. Dano, alcance etc. em `Combat`.
2. `src/shared/Config/HudConfig.luau`: trocar `ability = nil` por `ability = "Nova"` na vaga V.
3. `src/server/Services/AbilityService.luau`: criar `handlers.Nova` (usar `spend`, `broadcast`, `strikeLater`).
4. `src/client/Controllers/StyleController.luau`: criar `events.Nova` (animação, efeitos, `HUD.flash("Nova")`).
5. Ícone: só de um pacote licenciado; sem pacote, a vaga mostra apenas o nome.
6. Se tiver animação nova: adicionar em `src/shared/Config/AnimationData.luau`.

## Regras de código
- O servidor decide custo, recarga, dano e estado. O cliente só pede.
- Valores ajustáveis ficam em `src/shared/Config/`.
- Não criar um segundo serviço, controlador ou HUD para a mesma coisa: edite o que já existe.

## Estado atual (31/12/2026)
- **Em uso:** `AbilityService` + `Combat/CombatService` (servidor), `StyleController` + `UI/HUD` (cliente).
- **Combate único:** `src/shared/Combat/CombatCore.luau` (hitbox, alvo, dano, stun, knockback, lançamento).
  Dano e alcance em `CombatDamage.luau`. Player e Dummy usam `CombatFighter.luau`.
- Os quatro especiais (`src/combo_*`) continuam com a própria sequência, mas acertam pelo mesmo núcleo.
  Eles só rodam com `FightStyle = PulsoAstral`.
- **Estilos:** Pulso Astral (`StyleConfig`) e Manto Nulo (`GravityConfig`), listados em `StyleCatalog`.
  Manto Nulo usa Arrasto (H), Cratera (G), Orbe (E) e Colapso (R). Destruição em blocos:
  `DestructionService` + peças com tag `Destructible` na arena.
  A arena (`ArenaService`) é uma rua reta com os modelos do kit City da Shuriken, portas viradas para a rua. O dono autorizou usar esses modelos no jogo. A organização da rua segue a referência Fallstreet. O import do Studio deixa as malhas brancas; `CityKitColors` devolve as cores do kit, e o verde forte de toldo, contentor, banca e metrô vira tijolo ou cinza. As paredes do kit ficam com o visual do modelo. Um golpe com dano solta só um trecho local de blocos na parede e quebra peças perto do impacto, inclusive vidro, rato e props pequenos. Os destroços não causam dano. Os modelos ficam em `assets/city-kit/models/city-kit.rbxm` e o Rojo coloca esse arquivo em `ServerStorage.CityKit`. Se ainda estiverem no Workspace com o nome Scene, o Play copia eles na hora. Qualquer golpe com dano, de qualquer estilo, fere peças `Destructible` pelo `CombatCore`; com vida 1 em `DestructionConfig`, o bloco quebra. Colapso continua puxando destroços pelo `DestructionService`.
- **Não usados pelo jogo, não editar esperando efeito:** `Services/CombatService`, `UI/CombatHUD`,
  `Config/CombatConfig`, `Config/CombatAnimationData`. `docs/COMBAT_REBUILD.md` descreve esse código parado.
- Atualize esta seção quando isso mudar.

## Trabalhando em grupo
- Antes de começar: `git pull`. Um assunto por branch/commit, com mensagem que diga o que realmente mudou.
- Não sobrescrever o projeto com um zip antigo. Conferir `git status` e `git diff` antes do commit.
- Testar no Play do Studio (Saída sem erros) antes de juntar. Diga claramente o que não foi testado.

> Claude Code lê este arquivo sozinho. No chat do Claude, peça: "leia o CLAUDE.md do repositório antes".

## Menu: processo (plugin roblox-ui-maker)
Telas em `ui/` (`python3 ui/build.py`, abrir `ui/index.html`). Ler `ui/LESSONS.md`. O visual foi levado para o jogo em `src/client/UI/` (código, via Rojo). Mudou a tela em `ui/`,
mude também o Luau. Não desenhar ícones: usar um pacote licenciado.

# Integração dos quatro ataques novos

Extraia este ZIP diretamente na raiz do repositório `jogodeluta`.

## Hotbar — exatamente quatro ataques

| Ataque | Teclado | Controle |
|---|---:|---|
| Combo Starter | H | R1 |
| Combo Ender | G | X |
| Combo Extender | F | Y |
| Combo Counter | R | L1 |

Os dois ataques antigos da hotbar anterior (Rajada/Special e o Extensor legado) saem da barra. O conjunto ativo passa a ser somente os quatro ataques acima.

M1 continua sendo o combo básico; Q continua como esquiva; Shift passa a ser Defesa, pois F agora é Combo Extender. T equipa/desequipa o Pulso Astral; J fica reservado para o painel; C continua como demonstração.

## Instalação

1. Pare o Play Test e pare `rojo serve`.
2. Extraia este ZIP na raiz do projeto, substituindo os arquivos quando solicitado.
3. Inicie novamente `rojo serve`.
4. Reconecte o plugin Rojo no Roblox Studio e faça um Play Test novo.
5. Equipe o Pulso Astral na tela de seleção.

O `default.project.json` já inclui os quatro módulos em `ReplicatedStorage`, os quatro scripts de servidor em `ServerScriptService` e os quatro LocalScripts em `StarterPlayerScripts`.

## Organização

- `src/combo_starter/` — Combo Starter e `GolpeAgarrao`.
- `src/combo_ender/` — Combo Ender e `GolpeEnder`.
- `src/combo_extender/` — Combo Extender e `GolpeExtensor`.
- `src/combo_counter/` — Combo Counter e `GolpeCounter`.
- `assets/source-models/` — modelos `.rbxmx` originais da última entrega, preservados.
- `assets/sounds/ComboCounter/` — arquivos OGG recebidos, preservados como fontes.

## Integração do Counter

O Combo Counter cria `ServerStorage.TentarContraAtaque`. Starter, Ender e Extender já chamam essa função antes de aplicar seus golpes. O `CombatService` do jogo também foi atualizado para consultar o Counter antes do dano do combo M1 e das habilidades do sistema principal.

## Áudios

Os OGGs foram incluídos em `assets/sounds/ComboCounter/`. Para tocá-los no Roblox, envie-os pelo Asset Manager e coloque os IDs `rbxassetid://...` nos campos `Sons` dos respectivos módulos `Config`. Sem IDs, cada golpe usa os sons substitutos previstos no próprio código.

## Preservação

Os scripts e módulos dos quatro ataques foram extraídos dos quatro `.rbxmx` do arquivo `ComboCounter.zip`. A lógica dos ataques foi mantida; as únicas adaptações de integração são os caminhos dos módulos para `ReplicatedStorage` e a substituição dos botões móveis isolados do ContextActionService por pontes de entrada conectadas à hotbar principal.

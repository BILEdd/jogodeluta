# Pulso Astral: manoplas de combate

## Testar
1. `rojo serve`, conecte o plugin no Studio e use avatar **R15**.
2. Play. `G` abre a seleção; **Equipar** coloca as duas luvas.

## Controles
| Tecla | Ação | Custo / recarga |
|---|---|---|
| M1 (segure) | Combo: jab, cruzado, gancho, chute giratório | sem custo |
| E (segure e solte) | Punho Eco; na faixa dourada (0,85–1,10 s) vira Fenda Negra | 25 / 4 s |
| R | Rajada Astral: 8 socos e gancho ascendente | 70 / 16 s |
| Q | Investida | 10 / 1,8 s |
| F (segure) | Defesa: só 20% do dano vindo da frente | sem custo |
| G / H / C / T | Guardar luvas / painel / demonstração / reiniciar dummy | |

## Combate
O servidor calcula alcance, ângulo, parede, dano, defesa e atordoamento (`server/Combat/CombatService.luau`).
Valores em `Combat`, no `StyleConfig.luau`. `PvP = false` deixa só o dummy levar dano.

Inspiração de ritmo (nomes e coreografia são próprios): o impacto duplo atrasado e o golpe de
tempo exato de Jujutsu Kaisen.

## Modelos do Blender
Sem importar nada, o jogo monta as luvas com Parts. Para usar os meshes:
1. 3D Importer → `assets/models/LuvaAstral.fbx`, com as peças separadas e os nomes mantidos.
2. Coloque o Model em `ReplicatedStorage > PulsoAstralAssets > LuvaAstral`.
3. Os meshes só são usados se **todos** estiverem lá. A orientação da importação ainda não foi testada no Studio.

## Regenerar (em `assets/blender`)
```
blender -b -P build_assets.py
python3 export_animations.py && python3 check_anims.py
blender -b -P render_previews.py -- ../previas
```

## Falta testar no Studio (Test > 2 jogadores)
- [ ] Output sem erros; luvas encaixadas nas duas mãos.
- [ ] Combo, Eco, Fenda Negra, Rajada, Investida e Defesa.
- [ ] Dano, empurrão e atordoamento no outro jogador e no dummy.
- [ ] Morrer durante carga, defesa e cutscene.
- [ ] Celular: carga com um dedo enquanto o outro move a câmera.

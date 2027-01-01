# Pulso Astral: manoplas de combate

## Testar
1. `rojo serve`, conecte o plugin no Studio e use avatar **R15**.
2. Play. `G` abre a seleção; **Equipar** coloca as duas manoplas.

## Visual das manoplas

O visual de referência é uma manopla mecânica preta/grafite, com placas sobrepostas,
detalhes dourados, núcleo ciano luminoso e acentos violetas. O modelo de alta qualidade
está em `assets/models/LuvaAstral.fbx`.

Para ativar essa geometria no Studio:
1. Importe `assets/models/LuvaAstral.fbx` usando o **3D Importer**.
2. Preserve os nomes das 22 meshes (11 por lado).
3. Coloque o Model em `ReplicatedStorage > PulsoAstralAssets > LuvaAstral`.

O FBX não é instanciado automaticamente pelo Rojo. Sem todas as meshes nesse caminho,
`GloveBuilder` usa o fallback de Parts, que tem aparência mais simples, e avisa no Output
quais nomes estão faltando. O Combo Counter mantém a manopla equipada; não cria mais
esferas temporárias por cima dela.

## Controles
| Tecla | Ação | Custo / recarga |
|---|---|---|
| M1 (segure) | Combo: jab, cruzado, gancho, chute giratório | sem custo |
| E (segure e solte) | Punho Eco; na faixa dourada (0,85–1,10 s) vira Fenda Negra | 25 / 4 s |
| R | Rajada Astral: 8 socos e gancho ascendente | 70 / 16 s |
| Q | Investida | 10 / 1,8 s |
| F (segure) | Defesa: só 20% do dano vindo da frente | sem custo |
| G / H / C / Y | Guardar luvas / painel / demonstração / reiniciar dummy | |

## Combate
O servidor calcula alcance, ângulo, parede, dano, defesa e atordoamento
(`server/Combat/CombatService.luau`). Valores em `Combat`, no `StyleConfig.luau`.
`PvP = false` deixa só o dummy levar dano.

Inspiração de ritmo (nomes e coreografia são próprios): o impacto duplo atrasado e o golpe de
tempo exato de Jujutsu Kaisen.

## Regenerar (em `assets/blender`)
```bash
blender -b -P build_assets.py
python3 export_animations.py && python3 check_anims.py
blender -b -P render_previews.py -- ../previas
```

## Falta testar no Studio (Test > 2 jogadores)
- [ ] Output sem erros; manoplas encaixadas nas duas mãos.
- [ ] Combo, Eco, Fenda Negra, Rajada, Investida e Defesa.
- [ ] Dano, empurrão e atordoamento no outro jogador e no dummy.
- [ ] Morrer durante carga, defesa e cutscene.
- [ ] Celular: carga com um dedo enquanto o outro move a câmera.

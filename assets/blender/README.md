# Blender assets — Manopla de Rua

Recomendado: Blender 4.2 ou superior com o exportador FBX habilitado.

## Geração
Na raiz do projeto, execute:

    blender -b -P assets/blender/build_assets.py
    blender -b -P assets/blender/render_previews.py

O gerador cria a braçadeira cosmética em Blender, a biblioteca de meshes de impacto e atualiza src/shared/Config/GloveData.luau.

## Direção da braçadeira
- Base de couro marrom escuro com variações de desgaste.
- Bandagens de linho cru.
- Placas sobrepostas de aço escurecido.
- Rebites e pequenas fivelas em bronze envelhecido.
- Faixa estreita de tecido vermelho queimado.
- Sem núcleo luminoso, placas holográficas ou partes funcionais de corrente.

O arquivo .blend mantém os materiais procedurais, ruído e relevo para edição. O FBX é a versão para importar no Roblox Studio; revise escala, pivôs e materiais após a importação.

## Biblioteca VFX
PulsoAstralVFX.fbx contém:
- FX_HitArc e FX_HitAccent para riscos de impacto.
- FX_BlockGuard para contato de bloqueio.
- FX_DashRibbon para rastros de movimento.
- FX_Skill1, FX_Skill2_A/B e FX_Skill3 para variações de golpes.
- FX_Skill4_Outer, FX_Skill4_Inner e FX_Skill4_Sigil para a sequência final.

Os meshes usam materiais foscos de papel, poeira e vermelho escuro; as partículas do Roblox completam poeira e pequenas faíscas.

## Importação no Roblox
1. Rode os dois comandos Blender.
2. Importe LuvaAstral.fbx pelo 3D Importer.
3. Preserve os nomes das meshes dentro de ReplicatedStorage/PulsoAstralAssets/LuvaAstral.
4. Importe PulsoAstralVFX.fbx para ReplicatedStorage/PulsoAstralAssets/VFX, preservando os nomes FX_*.
5. Confira encaixe e escala no rig R15.
6. Execute Play e revise o Output.

Os scripts produzem fontes editáveis. Eles não fazem upload automático de modelos ou animações para o Roblox.

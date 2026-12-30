# Blender assets — Pulso Astral

Recomendado: Blender 4.2 ou superior com o exportador FBX habilitado.

## Geração
Na raiz do projeto, no terminal do Windows:

    blender -b -P assets/blender/build_assets.py
    blender -b -P assets/blender/render_previews.py

O primeiro comando gera a luva, a biblioteca de malhas de VFX, os arquivos Blend, os FBX e atualiza GloveData.luau. O segundo renderiza vistas da luva para assets/images.

## Fonte da luva
- glove_spec.py contém a definição declarativa dos componentes.
- build_assets.py gera geometria bevelada, superfícies curvas, materiais metálicos/emissivos, FBX e arquivos Blend editáveis.
- Os objetos recebem nomes estáveis para o GloveBuilder identificar as peças importadas.

## Biblioteca VFX
PulsoAstralVFX.fbx contém malhas com os nomes FX_HitArc, FX_BlockGuard, FX_DashRibbon, FX_Skill1, FX_Skill2_A, FX_Skill2_B, FX_Skill3, FX_Skill4_Outer, FX_Skill4_Inner e FX_Skill4_Sigil.

Depois de importar no Roblox Studio, organize:
- LuvaAstral sob ReplicatedStorage/PulsoAstralAssets/LuvaAstral.
- As malhas FX_* sob ReplicatedStorage/PulsoAstralAssets/VFX.

Preserve o nome dos objetos. O código procura esses nomes e usa os meshes quando estiverem importados. Sem eles, usa VFX de fallback.

## Revisão
Verifique escala, pivôs, orientação e encaixe R15 antes de publicar os assets. Os scripts criam arquivos-fonte editáveis; não fazem upload automático para o catálogo do Roblox.

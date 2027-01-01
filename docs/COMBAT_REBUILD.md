# Reconstrução — Manopla de Rua

Branch: rebuild/pulso-astral-combat

## Direção do projeto
O primeiro estilo agora se chama **Manopla de Rua**. A prioridade visual é um combate corpo a corpo de arena urbana, com ritmo inspirado em Jujutsu Shenanigans.

A braçadeira é um acessório cosmético de proteção: couro gasto, bandagens de linho, placas metálicas sobrepostas, rebites e uma faixa de tecido vermelho. Não tem núcleo tecnológico, luz neon ou mecanismo de corrente.

A arena é um pátio urbano de treino com asfalto, calçadas, fachadas de concreto, vitrines escuras, grades, grafite, postes de rua, banco e caçamba.

## Combate
- M1 com quatro etapas, janela de sequência e input buffer.
- Variações do quarto M1: uppercut no chão com Espaço ou downslam quando o atacante está no ar.
- Block frontal validado no servidor; reduz WalkSpeed enquanto pressionado.
- Dash nas quatro direções.
- Hitstun e recuperação.
- Quatro habilidades: Soco Pesado, Varredura, Avanço Rápido e Sequência Final.
- Energia e cooldowns validados no servidor.
- Dummy R15 registra os testes sem receber dano.

## Direção dos VFX
- Poeira e fumaça curta no contato com o piso.
- Rastros curtos de movimento em papel/linho e vermelho escuro.
- Riscos gráficos de impacto e pequenos brilhos metálicos discretos.
- Flashes de contraste em golpes fortes.
- Sem aura permanente, orbes neon ou anéis de energia sci-fi.

## Arquivos principais
- src/server/Services/CombatService.luau — autoridade do combate.
- src/server/Services/ArenaService.luau — pátio urbano de treino.
- src/shared/Config/CombatConfig.luau — tempos, custos, cooldowns e hitboxes.
- src/shared/Config/CombatAnimationData.luau — keyframes R15 autorais.
- src/client/Controllers/StyleController.luau — entradas e sincronização.
- src/client/Controllers/AnimationController.luau — reprodução dos keyframes.
- src/client/Effects/VFX.luau — poeira, impactos e suporte a meshes Blender.
- src/client/UI/CombatHUD.luau — HUD com quatro habilidades.
- src/shared/Modules/GloveBuilder.luau — braçadeira cosmética no rig R15.
- src/shared/Config/GloveData.luau — configuração das peças.
- assets/blender/glove_spec.py — fonte dos componentes no Blender.
- assets/blender/build_assets.py — geração de modelos e VFX urbanos.

## Controles
- G: abrir seleção/equipar ou guardar.
- Mouse esquerdo: M1.
- Espaço durante o quarto M1 no chão: uppercut.
- Quarto M1 enquanto no ar: downslam.
- F pressionado: bloquear.
- Y perto do dummy: reiniciar o treino.
- Q: dash na direção do movimento; parado, dash frontal.
- 1–4: habilidades.
- Controle: R2 M1, L2 Block, B Dash, X/Y/A/R1 habilidades.
- H: painel.
- C: demonstração.
- Backspace: pular cutscene.

## Blender
Na raiz do repositório:
    blender -b -P assets/blender/build_assets.py
    blender -b -P assets/blender/render_previews.py

O gerador cria:
- assets/blender/LuvaAstral.blend
- assets/blender/PulsoAstralVFX.blend
- assets/models/LuvaAstral.fbx
- assets/models/PulsoAstralVFX.fbx
- src/shared/Config/GloveData.luau

Os previews são salvos em assets/images com os nomes ManoplaRua_frente.png, ManoplaRua_lateral.png, ManoplaRua_traseira.png e ManoplaRua_detalhe_aco.png. O projeto precisa importar os FBX em ReplicatedStorage/PulsoAstralAssets antes de usar os meshes finais em Play.

## Figma
O arquivo assets/ui/05_combat_hud.svg é um layout vetorial editável que pode ser importado no Figma. Nenhum arquivo .fig foi publicado.

## Testes e limitações
- Os arquivos Luau foram atualizados nesta branch.
- Não foi possível executar Roblox Studio, então Play e Test com dois clientes continuam pendentes.
- Blender não foi executado nesta sessão. Os scripts foram atualizados, mas os binários Blend/FBX atuais do repositório só serão regenerados quando o comando acima for rodado localmente.
- Os meshes FBX novos precisam ser importados e revistos no R15.
- As animações são keyframes R15 dirigidos por Luau; IDs publicados no Roblox ainda não existem.

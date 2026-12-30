# Reconstrução Pulso Astral — branch de trabalho

Branch: rebuild/pulso-astral-combat

## O que mudou
- O bootstrap do servidor deixou de iniciar o antigo AbilityService de três ações e inicia CombatService.
- O cliente usa Mouse1 para M1, F para bloquear, Q para dash e 1–4 para habilidades.
- O combo M1 tem quatro passos, janela de continuação e buffer curto.
- O quarto golpe usa uppercut se Espaço estiver pressionado no chão; no ar, usa downslam.
- Block é validado no servidor pela direção do atacante, aplica redução temporária de WalkSpeed e restaura o valor original ao soltar.
- Dash possui quatro direções.
- Quatro habilidades têm custos, cooldowns, animações e janelas de acerto próprias.
- O servidor executa as hitboxes e valida os estados.
- O dummy de treinamento continua registrando testes sem receber dano.
- O HUD foi redesenhado com quatro slots de habilidade.
- O VFX tenta carregar meshes criadas no Blender; sem os modelos importados, preserva os efeitos procedurais de fallback.

## Arquivos principais
- src/server/Services/CombatService.luau — autoridade do combate.
- src/shared/Config/CombatConfig.luau — parâmetros, custos, cooldowns e hitboxes.
- src/shared/Config/CombatAnimationData.luau — keyframes R15 próprios.
- src/client/Controllers/StyleController.luau — entradas e sincronização.
- src/client/Controllers/AnimationController.luau — reprodução dos keyframes.
- src/client/UI/CombatHUD.luau — HUD de quatro habilidades.
- src/client/Effects/VFX.luau — VFX procedurais e suporte a meshes importadas.
- assets/blender/glove_spec.py — fonte da geometria da luva.
- assets/blender/build_assets.py — geração de modelos da luva e biblioteca VFX.

## Controles
- G: abrir seleção/equipar ou guardar a luva.
- Mouse esquerdo: combo M1.
- Espaço durante o quarto M1 no chão: uppercut.
- Quarto M1 enquanto estiver no ar: downslam.
- F pressionado: bloquear.
- T perto do dummy: reiniciar o treinamento.
- Q: dash na direção de movimento; parado, dash frontal.
- 1, 2, 3, 4: habilidades.
- Controle: R2 M1, L2 Block, B Dash, X/Y/A/R1 habilidades.
- H: painel de controles.
- C: demonstração cinematográfica.
- Backspace: pular cutscene.

## Ferramentas e limites desta sessão
- As alterações Luau foram escritas diretamente nesta branch do GitHub.
- Não foi possível abrir Roblox Studio nesta sessão; Play e Test com dois jogadores ainda precisam ser executados localmente.
- Blender não está instalado no ambiente de execução desta sessão. O script de geração foi atualizado, mas os binários .blend e .fbx precisam ser regenerados no computador local.
- O projeto Figma não foi criado diretamente. Foi preparado um SVG editável para importar no Figma quando desejar.
- As animações são keyframes R15 dirigidos pelo controlador Luau. IDs oficiais só existem depois da publicação pelo Roblox Studio.

## Regenerar os modelos no Windows
Na raiz do repositório, execute:
blender -b -P assets/blender/build_assets.py

O script gera:
- assets/blender/LuvaAstral.blend
- assets/blender/PulsoAstralVFX.blend
- assets/models/LuvaAstral.fbx
- assets/models/PulsoAstralVFX.fbx
- assets/images/LuvaAstral_frente.png
- assets/images/LuvaAstral_lateral.png
- assets/images/LuvaAstral_traseira.png
- assets/images/LuvaAstral_detalhe_nucleo.png
- src/shared/Config/GloveData.luau

## Importação no Roblox Studio
1. Rode o script acima no Blender instalado localmente.
2. Importe LuvaAstral.fbx pelo 3D Importer.
3. Organize as meshes com seus nomes preservados dentro de ReplicatedStorage/PulsoAstralAssets/LuvaAstral.
4. Importe PulsoAstralVFX.fbx e organize as meshes dentro de ReplicatedStorage/PulsoAstralAssets/VFX.
5. Confira orientação, escala e encaixe no R15 antes de publicar.
6. Rode rojo serve, conecte o plugin e teste com Avatar R15.
7. Verifique o Output em Play e em Test com dois clientes.

A importação dos modelos FBX é necessária para substituir visualmente os fallbacks e usar os meshes de VFX produzidos pelo Blender. Os FBX antigos do repositório não foram substituídos por arquivos novos nesta sessão.

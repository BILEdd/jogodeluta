# Pulso Astral — primeiro estilo de combate

O estilo foi reconstruído na branch rebuild/pulso-astral-combat. Consulte docs/COMBAT_REBUILD.md para a arquitetura e o procedimento atualizado.

## Controles
- G: selecionar, equipar ou guardar o estilo.
- Mouse esquerdo: combo M1 de quatro etapas.
- Espaço durante o quarto M1 no chão: uppercut.
- Quarto M1 no ar: downslam.
- F: bloquear enquanto pressionado.
- Q: dash frontal ou direcional conforme a movimentação.
- 1–4: quatro habilidades.
- T perto do dummy: reiniciar o treinamento.
- H: painel de controles.
- C: demonstração.
- Backspace: pular cutscene.

## Habilidades
1. Pulso Ressonante.
2. Órbita Condutora.
3. Passo de Sobrecarga.
4. Colapso Astral.

Os custos, cooldowns, hitboxes e janelas de acerto estão em src/shared/Config/CombatConfig.luau.

## Testes pendentes
O Roblox Studio não foi executado nesta sessão. Antes de publicar:
- [ ] Avatar definido como R15.
- [ ] Verificar M1, buffer, uppercut e downslam.
- [ ] Verificar block frontal e restauração de WalkSpeed.
- [ ] Verificar dash nas quatro direções.
- [ ] Testar as quatro habilidades e cooldowns.
- [ ] Testar dummy e dois clientes.
- [ ] Verificar Output sem erros.
- [ ] Importar os FBX novos gerados pelo Blender.
- [ ] Conferir escala, orientação e encaixe da luva.

## Produção 3D
Fonte da luva: assets/blender/glove_spec.py.
Gerador Blender: assets/blender/build_assets.py.
Execute na raiz do projeto: blender -b -P assets/blender/build_assets.py.

Consulte docs/COMBAT_REBUILD.md para importação dos FBX e organização em ReplicatedStorage.

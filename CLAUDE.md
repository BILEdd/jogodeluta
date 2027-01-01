# Instruções do projeto — JogoDeLuta

Estas instruções são a referência operacional para qualquer agente ou pessoa que altere este repositório.

## Projeto e ferramenta

- Projeto Roblox em Luau.
- Sincronização local com Roblox Studio por Rojo.
- Arquivo de projeto: default.project.json.
- Servidor Rojo: execute rojo serve na raiz e conecte o plugin Rojo no Roblox Studio.
- Branch de integração atual: integration/combate-unificado.
- Não faça commits diretamente em main sem solicitação explícita.

## Leia antes de alterar

1. docs/COMBAT_STANDARDIZATION.md — arquitetura e regras do combate.
2. docs/PULSO_ASTRAL.md — primeiro estilo e seus controles.
3. docs/COMBAT_REBUILD.md e docs/COMBAT_REFERENCES.md — direção de combate, arena e referências.
4. docs/GAME_DESIGN.md — direção geral do jogo.
5. Para animações Roblox/Blender, consulte .agents/skills/animate-roblox-characters/SKILL.md e os arquivos de referência dessa skill.

Quando documentação e código divergirem, confirme o comportamento no código atual e atualize a documentação; não reintroduza automaticamente uma implementação antiga.

## Estrutura

- src/client: controladores locais, animações, VFX e interface.
- src/server: autoridade do servidor, combate, habilidades, Dummys, arena e destruição.
- src/shared: configurações e módulos compartilhados.
- src/combo_starter, src/combo_ender, src/combo_extender, src/combo_counter: quatro técnicas especiais integradas.
- assets/animations: assets e referências de animação.
- assets/blender, assets/models: fontes e exports de modelagem.
- assets/effects, vfx: texturas, meshes e recursos de efeitos.
- assets/city-kit: kit de construções e objetos urbanos.
- docs: documentação funcional e técnica.

## Arquitetura ativa

### Inicialização

O ponto de entrada do servidor é src/server/PulsoAstral.server.luau. Ele inicializa a arena, o AbilityService, o Dummy de treino e o atacante de treino.

### Estilos

- src/shared/Config/StyleCatalog.luau registra os estilos.
- src/shared/Config/StyleConfig.luau descreve o Pulso Astral.
- src/shared/Config/GravityConfig.luau descreve o Manto Nulo.
- src/server/Services/StyleService.luau controla a seleção/equipamento.
- A HUD deve obter nomes, teclas e habilidades a partir do estilo ativo. Não crie uma HUD separada por estilo.

### Combate — fonte única

- src/shared/Combat/CombatCore.luau é o núcleo autoritativo: detecção, validação de alvo, hitboxes, controle de acerto, dano, defesa, stun, knockback, lançamento e dano ambiental.
- src/shared/Combat/CombatDamage.luau é a fonte única para os valores por ataque em CombatDamage.Kinds.
- src/server/Services/CombatResolver.luau é apenas uma fachada de compatibilidade que encaminha para CombatCore; não deve conter regras próprias.
- src/server/Combat/CombatService.luau adapta os ataques básicos/habilidades do Pulso Astral para CombatDamage.attackSpec e CombatCore.
- src/server/Services/GravityCombat.luau implementa as mecânicas próprias do Manto Nulo, mas usa o mesmo CombatCore para validar e acertar personagens.
- Starter, Ender, Extender e Counter usam CombatCore diretamente ou por meio de CombatResolver.

Regras:
1. Não criar outro sistema de hitbox/dano/stun/knockback.
2. Novos ataques devem ter um registro em CombatDamage.Kinds.
3. Detecção e acerto devem passar por CombatCore ou pela fachada CombatResolver.
4. Não chamar Humanoid:TakeDamage diretamente em scripts de habilidades.
5. Não criar outro BindableFunction de counter, hitbox ou dano sem provar que a API existente não atende.
6. Não usar o resultado de VFX como confirmação de acerto. O servidor decide; o cliente só apresenta.
7. Parâmetros gerais do estilo, como PvP e fator de bloqueio, ficam na configuração do estilo. Valores individuais de ataques ficam em CombatDamage.Kinds.

### Players e Dummys

- src/shared/Combat/CombatFighter.luau padroniza os Humanoids e hurtboxes.
- Player: aplicar CombatFighter.applyPlayer depois de o Humanoid existir.
- Dummy: aplicar CombatFighter.applyDummy, manter a tag PulsoDummy e usar o mesmo CombatCore para receber dano e reações.
- Dummy de treino pode ter vida não letal e retorno ao ponto inicial; isso é política do Dummy, não uma lógica alternativa de hitbox/dano.
- O atacante de treino deve atacar via CombatCore.activate.

### Animações e VFX

- src/client/Controllers/AnimationController.luau é o controlador de animações.
- src/shared/Config/AnimationData.luau contém os dados de keyframes e marcadores.
- src/client/Effects/VFX.luau coordena os efeitos locais.
- Animação e VFX precisam usar os mesmos tempos/marcadores de impacto.
- Efeitos temporários precisam de limpeza e limites de quantidade.
- Não modificar dano, hitbox ou autoridade do servidor para obter um efeito visual.

### Modelagem e cidade

- Fontes de modelagem ficam em assets/blender; exports em assets/models.
- Confira a licença e inspecione scripts de modelos externos antes de incorporá-los.
- Para destruição ambiental, aproveite src/server/Services/DestructionService.luau e src/shared/Config/DestructionConfig.luau.
- Não tornar cada Part de um prédio simulada permanentemente. Use fragmentação controlada, limite de destroços e restauração.
- Atualize default.project.json quando incluir novos assets/scripts que precisem ser mapeados pelo Rojo.

## Como adicionar um estilo

1. Criar a configuração própria em src/shared/Config.
2. Registrar o estilo no StyleCatalog.
3. Definir habilidades, teclas, custos e recargas na configuração do estilo.
4. Adicionar os parâmetros de dano/hitbox no CombatDamage.Kinds.
5. Implementar a lógica específica da habilidade no servidor usando CombatCore.
6. Adicionar animações e marcadores ao AnimationData.
7. Criar VFX específicos sem duplicar o sistema de efeitos.
8. Confirmar que a HUD monta os slots dinamicamente a partir do estilo ativo.
9. Testar com Player, Dummy e dois clientes.

## Verificação obrigatória

Antes de declarar uma tarefa concluída:

- Conferir referências require, caminhos e mapeamento Rojo.
- Executar rojo build default.project.json quando o executável estiver disponível.
- Conferir o Output do Roblox Studio.
- Fazer Play Test com dois clientes para combate PvP.
- Testar os mesmos ataques contra Dummy.
- Testar PC e celular quando houver controles/HUD.
- Registrar explicitamente o que foi testado e o que ficou pendente.

Nunca declarar que um teste do Roblox Studio, de desempenho ou de física foi executado se ele não foi realmente executado.

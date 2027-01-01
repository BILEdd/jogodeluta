# Padrão unificado de combate

Este documento descreve a arquitetura que deve ser usada para todos os estilos, ataques, Players e Dummys.

## Fluxo oficial

- **Entrada, energia, recargas e escolha de estilo:** `src/server/Services/AbilityService.luau` e `StyleService.luau`.
- **Catálogo de estilos:** `src/shared/Config/StyleCatalog.luau`. Cada estilo fornece identidade, habilidades, teclas e parâmetros próprios.
- **Configuração de dano e hitbox:** `src/shared/Combat/CombatDamage.luau`. `CombatDamage.Kinds` é a fonte única para dano, stun, knockback, alcance, dimensões, cone e propriedades do ataque.
- **Núcleo de combate:** `src/shared/Combat/CombatCore.luau`. É a única autoridade para validar alvos, consultar hitboxes, impedir acertos duplicados, aplicar dano, defesa, stun, knockback, lançamento e acertos no cenário.
- **Compatibilidade de chamadas antigas:** `src/server/Services/CombatResolver.luau` encaminha chamadas para `CombatCore`; não deve conter regras próprias.
- **Ataques M1 e habilidades do Pulso Astral:** `src/server/Combat/CombatService.luau` cria o spec usando `CombatDamage.attackSpec` e chama `CombatCore`.
- **Quatro técnicas de combo:** Starter, Ender, Extender e Counter usam `CombatCore` por meio de `CombatResolver`.
- **Manto Nulo:** `src/server/Services/GravityCombat.luau` usa o mesmo núcleo para validar alvos e aplicar dano; os movimentos gravitacionais do cenário são efeitos específicos da habilidade.
- **Jogadores e Dummys:** `src/shared/Combat/CombatFighter.luau` padroniza Humanoid, vida e hurtbox. Players recebem `applyPlayer` quando o Humanoid existe; Dummys recebem `applyDummy` e a tag `PulsoDummy`.
- **Animações:** `src/client/Controllers/AnimationController.luau` reproduz as animações para os personagens observados pelo cliente.
- **VFX:** `src/client/Effects/VFX.luau` e módulos de efeitos cuidam apenas da apresentação. Um VFX nunca confirma um acerto nem aplica dano.
- **HUD:** `HudConfig` e `StyleCatalog` alimentam a interface compartilhada; cada estilo fornece seus slots e nomes sem duplicar a HUD.

## Regras obrigatórias para novos ataques

1. Adicionar os parâmetros do golpe em `CombatDamage.Kinds`. Não duplicar dano ou hitbox em uma segunda tabela por estilo.
2. Iniciar o golpe com `CombatCore.beginAttack(attacker, kind)` quando houver múltiplos passos ou janelas de acerto.
3. Consultar alvos por `CombatCore.queryBox`, `queryRadius`, `frontBox`, `limbBox` ou `CombatCore.activate`.
4. Aplicar dano com `CombatCore.applyHit` ou `CombatCore.activate`. Não usar `Humanoid:TakeDamage` em scripts de habilidades.
5. Aplicar stun por `CombatCore.applyStun` e lançamentos por `CombatCore.launch`. Não criar uma segunda implementação genérica de stun/knockback.
6. O servidor valida o resultado. O cliente só apresenta animações, HUD, câmera, som e VFX.
7. Jogadores e Dummys devem passar pelo mesmo fluxo de dano e detecção. Comportamentos de treino (vida não letal e retorno ao ponto inicial) são políticas do Dummy, não um segundo sistema de hitbox.
8. Movimentos especiais podem controlar temporariamente a posição durante uma coreografia, mas não devem reaplicar dano nem substituir o núcleo central.

## Regras para Dummys

- Criar/configurar Dummys usando `CombatFighter.applyDummy`.
- Manter a tag `PulsoDummy` para que hitboxes e animações reconheçam o personagem.
- Não aplicar dano manualmente no serviço de treino. O atacante de treino usa `CombatCore.activate`.
- A reação e o retorno ao ponto inicial passam por `CombatCore.reactDummy` e `CombatFighter.restoreDummy`.

## Histórico de integração

- `rebuild/pulso-astral-combat` já está contida no histórico de `ui/hud-reference-layout`; não precisa ser mesclada novamente.
- A contribuição de `fix/training-dummies-counter` está representada por uma implementação mais nova no branch de HUD: o atacante de treino já usa `CombatCore`, enquanto a versão antiga aplicava dano e knockback diretamente. Não importar a versão antiga por cima.
- `ui/hud-minimalista-mobile` é uma alteração alternativa e isolada de HUD feita sobre a base antiga. Foi mantida como referência separada porque substituiria a HUD dinâmica mais recente; qualquer melhoria responsiva deve ser portada seletivamente e testada.
- A branch consolidada é `integration/combate-unificado`. As branches-fonte devem permanecer intactas até a validação final.

## Validação antes de publicar

- [ ] `rojo build default.project.json` termina sem erro.
- [ ] Studio: equipar/desequipar cada estilo e alternar entre Pulso Astral e Manto Nulo.
- [ ] Testar M1, Starter, Ender, Extender e Counter contra Dummy e outro Player.
- [ ] Testar Arrasto, Cratera, Orbe e Colapso contra Dummy e outro Player.
- [ ] Testar defesa frontal/traseira, esquiva, stun, hitstop, knockback e lançamento.
- [ ] Testar Player com `UseJumpPower = true` e `UseJumpPower = false`; o stun deve bloquear salto e restaurar o valor original.
- [ ] Testar todos os Dummys: receber dano, reagir, retornar ao ponto e atacar com a mesma validação central.
- [ ] Testar cidade/destruição, reset do cenário e limites de destroços.
- [ ] Fazer Play Test com dois clientes e conferir Output sem erros.
- [ ] Testar PC e celular.

Os testes de Roblox Studio precisam ser executados no ambiente local. Uma alteração publicada no GitHub não deve ser considerada testada até esses passos serem executados.

Os efeitos são gerados por código (`src/client/Effects/VFX.luau`).

## Texturas em uso agora
O Play usa texturas que já vêm no Roblox (`rbxasset://textures/particles/...`), listadas em `src/shared/Config/EffectsConfig.luau`. Isso não exige upload.

## Pack licenciado
`assets/effects/kenney/` guarda o Particle Pack do Kenney, licença CC0.
Fonte: https://kenney.nl/assets/particle-pack
Espelho Git: https://github.com/Calinou/kenney-particle-pack

Os 8 PNG usados pelo combate já foram publicados no Roblox. Os `rbxassetid://` estão em `EffectsConfig.KenneyIds` e também em `assets/effects/kenney-ids.txt`. Se um ID for apagado, o jogo volta para a textura nativa correspondente.

Não usar pack ripado de outro jogo Roblox. O `CLAUDE.md` proíbe copiar efeitos de outros jogos.

Impacto de combate: flash curto, faísca, poeira, fumaça e onda de choque.
A arena urbana é montada em `src/server/Services/ArenaService.luau`.

# Luva Astral — manoplas do Pulso Astral

Este é o modelo 3D de referência das luvas equipadas no estilo **Pulso Astral**.
A fonte editável fica em `LuvaAstral.blend`; a especificação de peças e posições fica
em `glove_spec.py`.

## Direção visual

- Armadura mecânica preta e grafite, com placas sobrepostas e bordas chanfradas.
- Detalhes metálicos dourados nas juntas, garras e contorno do núcleo.
- Núcleo circular ciano luminoso no dorso de cada mão.
- Linhas de energia ciano e pequenos acentos violetas no antebraço.
- Braçadeira robusta envolvendo o antebraço, com placas segmentadas e estrutura lateral.
- Par simétrico: a luva esquerda é espelhada a partir da direita.

## Gerar os arquivos

Na raiz do projeto, execute:

```bash
blender -b -P assets/blender/build_assets.py
blender -b -P assets/blender/render_previews.py
```

O gerador atualiza:
- `assets/models/LuvaAstral.fbx`: modelo para importar no Roblox Studio.
- `assets/blender/LuvaAstral.blend`: fonte editável com materiais e geometria.
- `src/shared/Config/GloveData.luau`: posições, escalas e nomes usados pelo jogo.

## Ativar o modelo detalhado no Roblox Studio

O FBX não é carregado automaticamente pelo Rojo. Para usar a geometria 3D em jogo:

1. Abra o Roblox Studio e use **3D Importer** para importar `assets/models/LuvaAstral.fbx`.
2. Preserve os nomes das 22 meshes importadas (11 por lado).
3. Coloque o Model resultante em `ReplicatedStorage > PulsoAstralAssets > LuvaAstral`.
4. Execute Play e confira o encaixe no avatar R15.

Os nomes importados precisam corresponder aos nomes da tabela `Meshes` em
`src/shared/Config/GloveData.luau`. O `GloveBuilder` só ativa o FBX quando todos
estão presentes. Se faltar qualquer mesh, ele usa o fallback feito de Parts e mostra
no Output quais nomes precisam ser importados.

## Observação

O Combo Counter não deve criar luvas esféricas temporárias: o personagem já deve manter
a manopla do estilo Pulso Astral durante a postura e o contra-ataque.

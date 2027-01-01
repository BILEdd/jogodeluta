# Modelo Roblox das Luvas Astrais

Esta pasta é mapeada pelo Rojo para `ReplicatedStorage.PulsoAstralAssets`.

## Importar o modelo detalhado

O arquivo-fonte está em `assets/models/LuvaAstral.fbx`. O Rojo não converte FBX em instâncias Roblox; faça a conversão uma vez pelo Roblox Studio:

1. Abra o projeto no Roblox Studio e conecte o Rojo.
2. Use **3D Importer** para importar `assets/models/LuvaAstral.fbx`.
3. Na hierarquia importada, confirme que há 22 MeshParts com os nomes abaixo. Não renomeie nem una as peças:
   - `M_D_H_Couro`, `M_D_H_Grafite`, `M_D_H_Ouro`, `M_D_H_Ciano`, `Nucleo`
   - `M_D_F_Faixa`, `M_D_F_Ouro`, `M_D_F_Couro`, `M_D_F_Grafite`, `M_D_F_Ciano`, `M_D_F_Violeta`
   - `M_E_H_Couro`, `M_E_H_Grafite`, `M_E_H_Ouro`, `M_E_H_Ciano`, `Nucleo_E`
   - `M_E_F_Faixa`, `M_E_F_Ouro`, `M_E_F_Couro`, `M_E_F_Grafite`, `M_E_F_Ciano`, `M_E_F_Violeta`
4. Agrupe as 22 MeshParts em um único **Model** chamado `LuvaAstral`. Não mantenha as peças dentro de um Model adicional.
5. Salve esse Model como `assets/roblox/LuvaAstral.rbxm` (File → Save to File).

Com o arquivo no caminho acima, o Rojo o disponibiliza em:

```text
ReplicatedStorage
└── PulsoAstralAssets
    └── LuvaAstral
        ├── M_D_H_Couro
        ├── ...
        └── Nucleo_E
```

O `GloveBuilder` valida os nomes definidos em `src/shared/Config/GloveData.luau`, clona as MeshParts e as solda às mãos e aos antebraços R15. As poses continuam movimentando os membros do personagem; não é necessário soldar as luvas diretamente ao HumanoidRootPart.

## Verificação

Ao iniciar o jogo, confira o Output. Se o modelo estiver ausente ou incompleto, o `GloveBuilder` avisa quais meshes faltam e usa o fallback de Parts. Quando todas as 22 peças forem encontradas, o modelo detalhado será usado automaticamente.

Não coloque o FBX diretamente nesta pasta: o arquivo precisa ser convertido e salvo como `.rbxm` pelo Studio.

# Malhas do choque do Pulso Astral

Arquivos originais deste projeto, modelados no Blender. Não são assets de Street Fighter nem de outro jogo.

- `pulso-crescente.fbx`: marca curva do acerto
- `pulso-lasca.fbx`: lasca curta que sai para frente
- `build_meshes.py`: gera as duas malhas

Licença: obra original do repositório. Pode ser usada neste jogo.

## O que o Play mostra agora

O Rojo sincroniza o efeito em código. O acerto usa BillboardGui, ParticleEmitter, Beam e Trail com as texturas Kenney CC0 já publicadas:

- Flare: clarão curto no contato e feixe na direção do soco
- Slash: crescente da marca e do rastro
- Spark: faíscas para frente
- Twirl: arco curto no clarão e giro da carga
- Dirt e Smoke: poeira baixa só no golpe pesado

## O que ainda depende do Studio

As malhas FBX só entram no Play depois do upload no Studio e da troca do MeshId no código. Enquanto isso, o choque visível não usa essas malhas.

Nenhum asset novo foi baixado nesta passagem. Os IDs publicados continuam em `assets/effects/kenney-ids.txt`.

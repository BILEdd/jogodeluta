"""Manopla de Rua: manopla de couro, tecido e metal gasto.
Peça cosmética de personagem. Todas as correntes/argolas são ornamentais e fixas."""
COURO = "Couro"
COURO_ESCURO = "CouroEscuro"
ACO = "AcoGasto"
ACO_CLARO = "AcoClaro"
LINHO = "Linho"
VERMELHO = "Vermelho"
BRONZE = "Bronze"

P = []

def add(name, on, shape, size, pos, mat, rot=(0, 0, 0)):
    P.append(dict(name=name, on=on, shape=shape, size=size, pos=pos, mat=mat, rot=rot))

# Dorso da mão: couro por baixo e placas sobrepostas, sem núcleo tecnológico.
add("BaseDorso", "H", "capsule", (0.92, 0.30, 0.90), (0.02, 0.00, 0.00), COURO)
add("PlacaDorso", "H", "plate", (0.16, 0.39, 0.70), (0.42, 0.09, 0.00), ACO)
add("PlacaCentral", "H", "plate", (0.09, 0.29, 0.46), (0.54, 0.16, 0.00), ACO_CLARO)
add("FileteCentral", "H", "plate", (0.035, 0.20, 0.22), (0.60, 0.19, 0.00), BRONZE)
add("BordaDorsoA", "H", "plate", (0.08, 0.32, 0.07), (0.55, 0.08, -0.25), BRONZE)
add("BordaDorsoB", "H", "plate", (0.08, 0.32, 0.07), (0.55, 0.08, 0.25), BRONZE)

# Proteções individuais sobre as juntas dos dedos.
for i, z in enumerate((-0.31, -0.105, 0.105, 0.31), 1):
    add(f"ProtetorDedo{i}", "H", "plate", (0.16, 0.13, 0.16), (0.41, 0.16, z), ACO_CLARO, (0, 0, -8))
    add(f"RebiteDedo{i}", "H", "sphere", (0.065, 0.065, 0.065), (0.51, 0.22, z), BRONZE)
    add(f"FaixaDedo{i}", "H", "plate", (0.11, 0.055, 0.13), (0.31, -0.13, z), COURO_ESCURO)
add("ProtetorPolegar", "H", "plate", (0.20, 0.22, 0.18), (0.14, 0.09, -0.55), ACO, (18, 0, -18))
add("CorreiaPolegar", "H", "plate", (0.11, 0.07, 0.20), (0.04, -0.07, -0.56), COURO)

# Corpo da braçadeira: couro grosso, faixas de linho e placas sobrepostas.
add("BaseBracadeira", "F", "capsule", (0.90, 0.94, 0.90), (0.00, 0.00, 0.00), COURO_ESCURO)
add("PainelCouroFrontal", "F", "plate", (0.15, 0.67, 0.72), (0.53, 0.02, 0.00), COURO)
add("PlacaAntebraco", "F", "plate", (0.18, 0.61, 0.68), (0.63, 0.06, 0.00), ACO)
add("PlacaSobreposta", "F", "plate", (0.11, 0.38, 0.48), (0.72, 0.13, 0.00), ACO_CLARO)
add("ReforcoLateralA", "F", "plate", (0.12, 0.50, 0.17), (0.57, 0.00, -0.34), ACO)
add("ReforcoLateralB", "F", "plate", (0.12, 0.50, 0.17), (0.57, 0.00, 0.34), ACO)
add("FileteBronze", "F", "plate", (0.035, 0.43, 0.045), (0.785, 0.10, 0.00), BRONZE)

# Bandagens grossas cobrindo partes do bracelete.
for i, y in enumerate((-0.39, -0.22, 0.24, 0.39), 1):
    add(f"Bandagem{i}", "F", "torus", (0.98, 0.13, 0.98), (0.00, y, 0.00), LINHO, (0, 0, (i % 2) * 8))
# Tiras de couro e tecido cruzando a braçadeira.
add("TiraCouroA", "F", "plate", (0.10, 0.45, 0.12), (0.69, -0.20, -0.22), COURO, (0, 0, -12))
add("TiraCouroB", "F", "plate", (0.10, 0.45, 0.12), (0.69, 0.20, 0.22), COURO, (0, 0, 12))
add("TiraVermelha", "F", "plate", (0.065, 0.46, 0.055), (0.74, 0.00, 0.22), VERMELHO, (0, 0, 8))

# Rebites e fivela de metal envelhecido.
for i, y in enumerate((-0.22, 0.22), 1):
    for j, z in enumerate((-0.27, 0.27), 1):
        add(f"RebiteLateral{i}{j}", "F", "sphere", (0.075, 0.075, 0.075), (0.72, y, z), BRONZE)
add("FivelaBase", "F", "plate", (0.12, 0.19, 0.24), (0.73, -0.31, 0.00), ACO_CLARO)
add("FivelaCentro", "F", "plate", (0.045, 0.10, 0.12), (0.80, -0.31, 0.00), BRONZE)

# Pequena sequência de elos decorativos, presos à braçadeira; não se soltam nem atuam como ferramenta.
for i, z in enumerate((-0.28, -0.14, 0.00, 0.14, 0.28), 1):
    add(f"EloOrnamental{i}", "F", "torus", (0.17, 0.12, 0.12), (0.76, 0.27, z), ACO_CLARO, (0, 0, 22 if i % 2 else -22))

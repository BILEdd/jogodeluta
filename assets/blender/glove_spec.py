"""Fonte única da luva. Coordenadas em studs, no padrão Roblox (Y para cima, -Z para frente),
relativas ao centro de RightHand ("H") ou RightLowerArm ("F"). +X é o dorso da mão."""
G, C, V, O = "Grafite", "Ciano", "Violeta", "Ouro"
P = []
def add(name, on, shape, size, pos, mat, rot=(0, 0, 0)):
    P.append(dict(name=name, on=on, shape=shape, size=size, pos=pos, mat=mat, rot=rot))
def frame(name, on, y, w, h, t, mat):
    """Aro vazado feito de 4 barras."""
    e = w / 2 - t / 2
    add(name + "F", on, "box", (w, h, t), (0, y, -e), mat)
    add(name + "T", on, "box", (w, h, t), (0, y, e), mat)
    add(name + "D", on, "box", (t, h, w - 2 * t), (e, y, 0), mat)
    add(name + "E", on, "box", (t, h, w - 2 * t), (-e, y, 0), mat)

# mão
add("Palma", "H", "box", (1.08, 0.38, 1.08), (0, 0, 0), G)
add("PlacaDorso", "H", "box", (0.16, 0.44, 0.86), (0.60, 0.02, 0), G)
add("MolduraTopo", "H", "box", (0.08, 0.05, 0.78), (0.69, 0.23, 0), O)
add("MolduraBase", "H", "box", (0.08, 0.05, 0.78), (0.69, -0.20, 0), O)
add("Nucleo", "H", "sphere", (0.34, 0.34, 0.34), (0.70, 0.02, 0), C)
for i, z in enumerate((-0.36, -0.12, 0.12, 0.36), 1):
    add(f"Junta{i}", "H", "box", (0.22, 0.14, 0.19), (0.54, -0.20, z), G)
    add(f"Dedo{i}", "H", "box", (0.20, 0.24, 0.18), (0.44, -0.34, z), G, (0, 0, -18))
    add(f"LuzDedo{i}", "H", "box", (0.04, 0.10, 0.07), (0.56, -0.33, z), C, (0, 0, -18))
add("Polegar", "H", "box", (0.24, 0.30, 0.20), (0.20, -0.14, -0.60), G, (20, 0, 0))
frame("FiletePalma", "H", 0.14, 1.12, 0.05, 0.06, V)
# antebraço
add("Punho", "F", "box", (1.10, 0.22, 1.10), (0, -0.40, 0), G)
frame("AroPunho", "F", -0.27, 1.16, 0.06, 0.09, O)
add("Bracal", "F", "box", (1.06, 0.50, 1.06), (0, -0.02, 0), G)
add("PlacaBraco1", "F", "box", (0.12, 0.46, 0.80), (0.58, 0.02, 0), G, (0, 0, -4))
add("PlacaBraco2", "F", "box", (0.10, 0.34, 0.62), (0.66, 0.20, 0), G, (0, 0, -8))
add("VeiaCiano", "F", "box", (0.04, 0.52, 0.09), (0.71, 0.02, 0), C, (0, 0, -6))
add("VeiaFrente", "F", "box", (0.06, 0.46, 0.04), (0.30, 0.0, -0.55), V)
add("VeiaTras", "F", "box", (0.06, 0.46, 0.04), (0.30, 0.0, 0.55), V)
frame("AroTopo", "F", 0.27, 1.15, 0.07, 0.09, O)
add("MolduraFrente", "H", "box", (0.08, 0.38, 0.05), (0.69, 0.015, -0.25), O)
add("MolduraTras", "H", "box", (0.08, 0.38, 0.05), (0.69, 0.015, 0.25), O)
add("ModuloFrente", "F", "box", (0.20, 0.30, 0.14), (0.52, 0.12, -0.55), O)
add("ModuloTras", "F", "box", (0.20, 0.30, 0.14), (0.52, 0.12, 0.55), O)

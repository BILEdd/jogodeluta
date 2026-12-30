"""Fonte da luva Pulso Astral. Coordenadas em studs Roblox, relativas à mão (H) ou antebraço (F).
Todos os elos são detalhes fixos e decorativos, não componentes funcionais."""
G, C, V, O = "Grafite", "Ciano", "Violeta", "Ouro"
P = []

def add(name, on, shape, size, pos, mat, rot=(0, 0, 0)):
    P.append(dict(name=name, on=on, shape=shape, size=size, pos=pos, mat=mat, rot=rot))

def frame(name, on, y, w, h, t, mat):
    e = w / 2 - t / 2
    add(name + "F", on, "plate", (w, h, t), (0, y, -e), mat)
    add(name + "T", on, "plate", (w, h, t), (0, y, e), mat)
    add(name + "D", on, "plate", (t, h, w - 2*t), (e, y, 0), mat)
    add(name + "E", on, "plate", (t, h, w - 2*t), (-e, y, 0), mat)

# Palma e carenagem em camadas.
add("Palma", "H", "capsule", (1.02, 0.34, 0.98), (0, 0, 0), G)
add("PlacaDorso", "H", "plate", (0.16, 0.46, 0.86), (0.59, 0.035, 0), G, (0, 0, -3))
add("MolduraTopo", "H", "plate", (0.09, 0.055, 0.78), (0.68, 0.245, 0), O)
add("MolduraBase", "H", "plate", (0.09, 0.055, 0.78), (0.68, -0.205, 0), O)
add("Nucleo", "H", "sphere", (0.34, 0.34, 0.34), (0.72, 0.02, 0), C)
add("NucleoAnel", "H", "torus", (0.46, 0.46, 0.13), (0.72, 0.02, 0), O, (0, 90, 0))
add("NucleoHalo", "H", "torus", (0.60, 0.60, 0.045), (0.72, 0.02, 0), V, (0, 90, 0))
add("MolduraFrente", "H", "plate", (0.08, 0.38, 0.06), (0.69, 0.015, -0.27), O)
add("MolduraTras", "H", "plate", (0.08, 0.38, 0.06), (0.69, 0.015, 0.27), O)

# Placas e juntas individuais.
for i, z in enumerate((-0.36, -0.12, 0.12, 0.36), 1):
    add(f"Junta{i}", "H", "cylinder", (0.22, 0.13, 0.18), (0.50, -0.19, z), O, (90, 0, 0))
    add(f"Dedo{i}", "H", "capsule", (0.20, 0.25, 0.17), (0.39, -0.34, z), G, (0, 0, -15))
    add(f"LuzDedo{i}", "H", "plate", (0.045, 0.10, 0.075), (0.52, -0.33, z), C, (0, 0, -15))
add("Polegar", "H", "capsule", (0.25, 0.31, 0.21), (0.18, -0.13, -0.59), G, (20, 0, 0))
frame("FiletePalma", "H", 0.145, 1.06, 0.055, 0.055, V)

# Braçadeira de antebraço com filetes, painéis e elos decorativos.
add("Punho", "F", "cylinder", (1.10, 0.20, 1.10), (0, -0.40, 0), G)
add("Bracal", "F", "capsule", (1.00, 0.62, 1.00), (0, -0.02, 0), G)
add("PlacaBraco1", "F", "plate", (0.13, 0.50, 0.82), (0.57, 0.04, 0), G, (0, 0, -4))
add("PlacaBraco2", "F", "plate", (0.11, 0.34, 0.62), (0.65, 0.20, 0), G, (0, 0, -8))
add("VeiaCiano", "F", "plate", (0.045, 0.55, 0.085), (0.72, 0.02, 0), C, (0, 0, -6))
add("VeiaFrente", "F", "plate", (0.06, 0.48, 0.045), (0.30, 0.0, -0.53), V)
add("VeiaTras", "F", "plate", (0.06, 0.48, 0.045), (0.30, 0.0, 0.53), V)
frame("AroPunho", "F", -0.27, 1.16, 0.09, 0.075, O)
frame("AroTopo", "F", 0.27, 1.12, 0.08, 0.075, O)

for i, angle in enumerate((-55, -33, -11, 11, 33, 55), 1):
    add(f"EloOrnamental{i}", "F", "torus", (0.18, 0.18, 0.055),
        (0.54, 0.11, (i - 3.5) * 0.16), O, (angle, 0, 0))
add("ModuloFrente", "F", "plate", (0.21, 0.30, 0.15), (0.53, 0.14, -0.55), O)
add("ModuloTras", "F", "plate", (0.21, 0.30, 0.15), (0.53, 0.14, 0.55), O)
add("LuzModuloFrente", "F", "plate", (0.045, 0.16, 0.09), (0.65, 0.15, -0.55), C)
add("LuzModuloTras", "F", "plate", (0.045, 0.16, 0.09), (0.65, 0.15, 0.55), C)

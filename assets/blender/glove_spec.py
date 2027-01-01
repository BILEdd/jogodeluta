"""Fonte única das luvas. Coordenadas em studs no padrão Roblox (Y para cima, -Z para frente),
relativas ao centro da mão ("H") ou do antebraço ("F"). Descreve a mão DIREITA (+X = dorso);
a esquerda é o espelho em X. A face -Y da mão é a que acerta o soco.
shape: box (taper = afinamento do topo, só no mesh), sphere, cyl (eixo X)."""
P = []
def add(name, on, shape, size, pos, mat, rot=(0, 0, 0), taper=1.0):
    P.append(dict(name=name, on=on, shape=shape, size=size, pos=pos, mat=mat, rot=rot, taper=taper))
def frame(name, on, y, w, h, t, mat, tilt=0):
    e = w / 2 - t / 2
    add(name+"F", on, "box", (w, h, t), (0, y, -e), mat, (0, 0, tilt))
    add(name+"T", on, "box", (w, h, t), (0, y, e), mat, (0, 0, tilt))
    add(name+"D", on, "box", (t, h, w-2*t), (e, y, 0), mat)
    add(name+"E", on, "box", (t, h, w-2*t), (-e, y, 0), mat)

# --- mão
add("Palma", "H", "box", (1.10, 0.40, 1.10), (0, 0, 0), "Couro")
add("Guarda", "H", "box", (0.40, 0.24, 1.18), (0.42, -0.22, 0), "Grafite", taper=0.85)
for i, z in enumerate((-0.42, -0.14, 0.14, 0.42), 1):
    add(f"Soqueira{i}", "H", "box", (0.34, 0.20, 0.23), (0.40, -0.40, z), "Ouro", taper=1.35)
    add(f"LuzNo{i}", "H", "box", (0.04, 0.07, 0.15), (0.63, -0.23, z), "Ciano")
    add(f"Dedo{i}", "H", "box", (0.58, 0.17, 0.24), (-0.12, -0.27, z), "Grafite")
add("Polegar1", "H", "box", (0.34, 0.34, 0.22), (0.16, -0.05, -0.64), "Couro", (18, 0, 0))
add("Polegar2", "H", "box", (0.24, 0.24, 0.20), (0.02, -0.28, -0.66), "Grafite", (30, 0, -20))
add("Dorso", "H", "box", (0.16, 0.40, 0.92), (0.60, 0.04, 0), "Grafite", taper=0.75)
add("AnelNucleo", "H", "cyl", (0.08, 0.46, 0.46), (0.69, 0.05, 0), "Ouro")
add("Miolo", "H", "cyl", (0.10, 0.34, 0.34), (0.70, 0.05, 0), "Grafite")
add("Nucleo", "H", "sphere", (0.25, 0.25, 0.25), (0.75, 0.05, 0), "Ciano")
for s, z in (("A", -0.34), ("B", 0.34)):
    add("Garra"+s, "H", "box", (0.09, 0.40, 0.09), (0.70, 0.02, z), "Ouro", (0, 0, 0), 0.4)
# --- antebraço
frame("Faixa1", "F", -0.43, 1.11, 0.11, 0.07, "Faixa", 5)
frame("Faixa2", "F", -0.29, 1.12, 0.11, 0.07, "Faixa", -6)
frame("AroPunho", "F", -0.17, 1.18, 0.07, 0.10, "Ouro")
add("Bracal", "F", "box", (0.98, 0.54, 0.98), (0, 0.12, 0), "Couro", taper=1.10)
for s, z in (("F", -1), ("T", 1)):
    add("Lateral"+s, "F", "box", (0.52, 0.40, 0.14), (0.02, 0.10, z*0.53), "Grafite", (0, 0, 0), 1.3)
    add("Trilho"+s, "F", "box", (0.66, 0.06, 0.17), (0.04, 0.33, z*0.54), "Ouro", (0, 0, 8))
    add("Correia"+s, "F", "box", (0.62, 0.07, 0.04), (-0.02, 0.10, z*0.62), "Faixa", (0, 0, -24))
add("Interna", "F", "box", (0.14, 0.42, 0.62), (-0.52, 0.12, 0), "Grafite", (0, 0, 0), 1.2)
frame("Gola", "F", 0.41, 1.14, 0.06, 0.08, "Grafite")
add("Placa1", "F", "box", (0.16, 0.30, 0.90), (0.57, -0.01, 0), "Grafite", (0, 0, -3), 0.9)
add("Placa2", "F", "box", (0.15, 0.30, 0.76), (0.64, 0.19, 0), "Grafite", (0, 0, -7), 0.85)
add("Placa3", "F", "box", (0.14, 0.34, 0.58), (0.71, 0.40, 0), "Grafite", (0, 0, -12), 0.55)
add("Esporao", "F", "box", (0.11, 0.46, 0.14), (0.75, 0.60, 0), "Ouro", (0, 0, -22), 0.12)
add("Fenda", "F", "box", (0.04, 0.44, 0.07), (0.79, 0.20, 0), "Ciano", (0, 0, -10))
for s, z in (("F", -0.56), ("T", 0.56)):
    add("Veia"+s, "F", "box", (0.06, 0.34, 0.05), (0.18, 0.11, z*1.09), "Violeta", (0, 0, 22))
    add("Rebite"+s, "F", "cyl", (0.10, 0.17, 0.17), (0.52, -0.01, z*0.82), "Ouro")

def mirrored(d):
    r = d["rot"]; p = d["pos"]
    return dict(d, name=d["name"]+"_E", pos=(-p[0], p[1], p[2]), rot=(r[0], -r[1], -r[2]))
ALL = [dict(d, side="D") for d in P] + [dict(mirrored(d), side="E") for d in P]

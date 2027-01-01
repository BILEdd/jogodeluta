-- gap: tempo desde o golpe anterior | mao: punho que bate (a outra segura o ombro)
-- forca: 1 a 3 | x/y: ponto no abdômen | avanco: quanto o alvo é empurrado
local golpes = {
	{ gap = 0.24, mao = "D", forca = 1, dano = 2, x =  0.15, y =  0.1, avanco = 0.06 },
	{ gap = 0.17, mao = "E", forca = 1, dano = 2, x = -0.3,  y =  0.3, avanco = 0.06 },
	{ gap = 0.15, mao = "D", forca = 1, dano = 2, x =  0.3,  y =  0.0, avanco = 0.06 },
	{ gap = 0.14, mao = "E", forca = 1, dano = 2, x = -0.15, y =  0.2, avanco = 0.08 },
	{ gap = 0.17, mao = "D", forca = 2, dano = 3, x =  0.25, y =  0.35,avanco = 0.14 },
	{ gap = 0.17, mao = "E", forca = 2, dano = 3, x = -0.3,  y = -0.05,avanco = 0.14 },
	{ gap = 0.19, mao = "D", forca = 2, dano = 3, x =  0.0,  y =  0.1, avanco = 0.2 },
	{ gap = 0.26, mao = "E", forca = 3, dano = 4, x = -0.15, y =  0.15,avanco = 0.35 },
	{ gap = 0.38, mao = "D", forca = 3, dano = 6, x =  0.05, y =  0.2, avanco = 0.6 },
}
local t = 0
for _, g in golpes do
	t += g.gap
	g.t = t
end
return { golpes = golpes, puxar = t + 0.24 }

-- Tabela única usada por servidor (dano/posição) e cliente (animação/efeitos).
-- gap: tempo desde o golpe anterior | mao: punho | prep/golpe/reacao: poses
-- alvo: parte atingida | lado: curva do rastro (x, y) | forca: 1 a 4 | avanco: empurrão
local golpes = {
	{ nome = "jab",        gap = 0.16, mao = "E", prep = "PrepJab",    golpe = "Jab",       reacao = "R_Rosto",    alvo = "Head",       lado = {-0.5, 0},  forca = 1, dano = 2, avanco = 0.25 },
	{ nome = "direto",     gap = 0.16, mao = "D", prep = "PrepDireto", golpe = "Direto",    reacao = "R_Rosto",    alvo = "Head",       lado = {0.5, 0},   forca = 1, dano = 2, avanco = 0.3 },
	{ nome = "ganchoE",    gap = 0.15, mao = "E", prep = "PrepGanchoE",golpe = "GanchoE",   reacao = "R_CostelaD", alvo = "UpperTorso", lado = {-3, 0},    forca = 2, dano = 2, avanco = 0.2 },
	{ nome = "ganchoD",    gap = 0.15, mao = "D", prep = "PrepGanchoD",golpe = "GanchoD",   reacao = "R_CostelaE", alvo = "UpperTorso", lado = {3, 0},     forca = 2, dano = 2, avanco = 0.2 },
	{ nome = "estomago",   gap = 0.16, mao = "D", prep = "PrepCorpo",  golpe = "Corpo",     reacao = "R_Estomago", alvo = "LowerTorso", lado = {0.8, -1},  forca = 2, dano = 3, avanco = 0.45 },
	{ nome = "baixo",      gap = 0.17, mao = "E", prep = "PrepBaixo",  golpe = "Baixo",     reacao = "R_Perna",    alvo = "Perna",      lado = {-2, -0.5}, forca = 2, dano = 2, avanco = 0.2 },
	{ nome = "gancho_alto",gap = 0.19, mao = "E", prep = "PrepGanchoE",golpe = "GanchoE",   reacao = "R_CabecaE",  alvo = "Head",       lado = {-3.5, 0.5},forca = 3, dano = 3, avanco = 0.35 },
	{ nome = "uppercut",   gap = 0.22, mao = "D", prep = "PrepUpper",  golpe = "Upper",     reacao = "R_Queixo",   alvo = "Head",       lado = {0.3, -3.5},forca = 3, dano = 4, avanco = 0.45 },
	{ nome = "martelo",    gap = 0.27, mao = "D", prep = "PrepMartelo",golpe = "Martelo",   reacao = "R_Nuca",     alvo = "Head",       lado = {0.8, 3.5}, forca = 3, dano = 4, avanco = 0.5 },
	{ nome = "figado",     gap = 0.29, mao = "E", prep = "PrepCorpoE", golpe = "CorpoE",    reacao = "R_Estomago", alvo = "LowerTorso", lado = {-2.5, -1}, forca = 3, dano = 4, avanco = 0.9 },
}
local t = 0
for _, g in golpes do
	t += g.gap
	g.t = t
end
return { golpes = golpes, final = t + 0.62 } -- pausa dramática antes do último golpe

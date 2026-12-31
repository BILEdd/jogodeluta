--!strict
-- Padrao unico de destruicao. Qualquer golpe com dano passa por estes valores.
local DestructionConfig = {
	-- Um golpe com dano quebra o bloco atingido. Vida 1 padroniza isso em todos os estilos.
	BlockHealth = 1,
	MeshHealth = 1,
	-- Soco quebra so o que esta na frente do golpe, nao a rua inteira.
	HitRadius = 4.5,
	HitHeight = 6,
	MaxDebris = 48,
	CrackDarken = 0.22,
	DebrisCount = 2,
	MinMarkSize = 0.2,
	MaxBreaksPerHit = 3,
	AreaBreaks = 10,
	WallCell = 2.35,
	WallThick = 1.15,
	WallPatch = 4.4,
	WallBlocks = 6,
}

return DestructionConfig

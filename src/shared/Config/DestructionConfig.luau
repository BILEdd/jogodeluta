--!strict
-- Padrão único de destruição do mapa (paredes, chão e objetos).
local DestructionConfig = {
	Cell = 2, -- tamanho do bloco que se solta (studs)
	HitRadius = 4.5, -- alcance de um golpe comum
	DebrisPerBlast = 30, -- cubos soltos por impacto
	MaxDebris = 110, -- limite de cubos no mapa
	DebrisLifetime = 10, -- segundos até sumirem
	RestoreTime = 60, -- segundos sem novos golpes até a parede voltar (0 = nunca)
}

return DestructionConfig

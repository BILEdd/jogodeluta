--!strict
-- TABELA UNICA DE DANO DO ESTILO.
-- Todos os golpes leem daqui; os configs antigos continuam funcionando,
-- mas o valor autoritativo fica centralizado neste modulo.
local CombatDamage = {}

CombatDamage.Kinds = {
	-- soco basico (Pulse1..4)
	Pulse1 = { damage = 4, stun = 0.35, knockback = 6 },
	Pulse2 = { damage = 4, stun = 0.35, knockback = 6 },
	Pulse3 = { damage = 5, stun = 0.45, knockback = 6 },
	Pulse4 = { damage = 9, stun = 0.60, knockback = 48 },
	-- tecnicas do estilo
	Starter = { damage = 8, stun = 0.30, knockback = 0 },
	StarterHit = { damage = 2, stun = 0 },
	Ender = { damage = 22, stun = 0.50, knockback = 0 },
	EnderHit = { damage = 2, stun = 0 },
	Extender = { damage = 18, stun = 0.25, knockback = 0 },
	ExtenderRepeat = { damage = 8, stun = 0.25, knockback = 0 },
	Counter = { damage = 18, stun = 0.50, knockback = 0 },
	-- tecnicas legadas do AbilityService
	Punch = { damage = 10, stun = 0.50, knockback = 14 },
	Echo = { damage = 9, stun = 0.60, knockback = 40 },
	Flash = { damage = 32, stun = 1.00, knockback = 65, breaksBlock = true },
	Rush = { damage = 3, stun = 0.35, knockback = 3 },
	Upper = { damage = 16, stun = 0.90, knockback = 30, lift = 55 },
}

function CombatDamage.get(kind: string): { [string]: any }
	return CombatDamage.Kinds[kind] or {}
end

return CombatDamage

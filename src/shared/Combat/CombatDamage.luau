--!strict
-- TABELA UNICA DE COMBATE.
-- Dano, stun, knockback, alcance e hitbox de cada golpe ficam aqui.
-- Os valores de dano preservam o balanceamento atual do estilo.
local CombatDamage = {}

CombatDamage.BlockFactor = 0.2

CombatDamage.Kinds = {
	-- soco basico (Pulse1..4)
	Pulse1 = { damage = 4, stun = 0.35, knockback = 6, range = 7, width = 4.6, height = 5.4, cone = 0.4, limb = "LeftHand", y = 0.35 },
	Pulse2 = { damage = 4, stun = 0.35, knockback = 6, range = 7, width = 4.6, height = 5.4, cone = 0.4, limb = "RightHand", y = 0.35 },
	Pulse3 = { damage = 5, stun = 0.45, knockback = 6, range = 7, width = 4.8, height = 5.4, cone = 0.3, limb = "LeftHand", y = 0.3 },
	Pulse4 = { damage = 9, stun = 0.60, knockback = 48, range = 9, width = 5.2, height = 5.6, cone = 0.1, limb = "RightFoot", y = 0.15 },
	-- tecnicas do estilo
	Starter = { damage = 8, stun = 0.30, knockback = 0 },
	StarterHit = { damage = 2, stun = 0 },
	Ender = { damage = 22, stun = 0.50, knockback = 0 },
	EnderHit = { damage = 2, stun = 0 },
	Extender = { damage = 18, stun = 0.25, knockback = 0 },
	ExtenderRepeat = { damage = 8, stun = 0.25, knockback = 0 },
	Counter = { damage = 18, stun = 0.50, knockback = 0 },
	-- dummy atacante
	NPC = { damage = 8, stun = 0.35, knockback = 12, lift = 3, range = 8, width = 5, height = 5.2, cone = 0.45, limb = "RightHand", y = 0.3 },
	-- tecnicas legadas do AbilityService
	Punch = { damage = 10, stun = 0.50, knockback = 14, range = 11, width = 5.2, height = 5.5, cone = 0.5, limb = "RightHand", y = 0.3 },
	Echo = { damage = 9, stun = 0.60, knockback = 40, range = 14, width = 5.4, height = 5.6, cone = 0.4, limb = "RightHand", y = 0.3 },
	Flash = { damage = 32, stun = 1.00, knockback = 65, range = 12, width = 5.4, height = 5.6, cone = 0.4, limb = "RightHand", y = 0.3, breaksBlock = true },
	Rush = { damage = 3, stun = 0.35, knockback = 3, range = 9, width = 5, height = 5.4, cone = 0.3, limb = "RightHand", y = 0.3 },
	Upper = { damage = 16, stun = 0.90, knockback = 30, lift = 55, range = 10, width = 5, height = 6, cone = 0.2, limb = "RightHand", y = 0.6 },
	-- Manto Nulo
	Arrasto = { damage = 6, stun = 0.40, knockback = 4, range = 28, width = 6, height = 6, cone = 0.25 },
	Cratera = { damage = 14, stun = 0.85, knockback = 8, lift = -20, range = 14, width = 14, height = 8, cone = 0 },
	Orbe = { damage = 10, stun = 0.40, knockback = 12, range = 8, width = 5, height = 5, cone = 0 },
	ColapsoTick = { damage = 3, stun = 0.20, knockback = 0 },
	Colapso = { damage = 28, stun = 1.00, knockback = 36, lift = 18, range = 16, width = 16, height = 12, cone = 0 },
	Destroco = { damage = 6, stun = 0.25, knockback = 10 },
}

function CombatDamage.get(kind: string): { [string]: any }
	return CombatDamage.Kinds[kind] or {}
end

function CombatDamage.attackSpec(kind: string, scale: number?): { [string]: any }
	local info = CombatDamage.get(kind)
	local spec = table.clone(info)
	spec.kind = kind
	spec.damage = (tonumber(info.damage) or 0) * (scale or 1)
	spec.blockFactor = CombatDamage.BlockFactor
	spec.breakBlock = info.breaksBlock == true
	return spec
end

return CombatDamage

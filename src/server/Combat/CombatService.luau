--!strict
-- Adaptador das técnicas do estilo para o núcleo único de combate.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleConfig = require(Shared.Config.StyleConfig)
local CombatDamage = require(Shared.Combat.CombatDamage)
local CombatCore = require(Shared.Combat.CombatCore)

local CombatService = {}

function CombatService.strike(player: Player, attacker: Model, kind: string, scale: number?)
	local info = CombatDamage.get(kind)
	local fallback = (StyleConfig.Combat :: any)[kind]
	if not (info.damage or fallback) then
		return
	end

	CombatCore.beginAttack(attacker, kind)
	local spec = CombatDamage.attackSpec(kind, scale)
	if spec.damage == 0 and fallback then
		spec.damage = (fallback.damage or 0) * (scale or 1)
		spec.stun = fallback.stun
		spec.knockback = fallback.knock
		spec.lift = fallback.lift
		spec.range = fallback.range
		spec.cone = fallback.cone
		spec.breakBlock = fallback.breaksBlock == true
	end
	spec.blockFactor = StyleConfig.Combat.BlockFactor or CombatDamage.BlockFactor

	CombatCore.activate(attacker, spec, {
		allowPlayers = StyleConfig.Combat.PvP ~= false,
		lineOfSight = true,
		maxTargets = 4,
	})
end

return CombatService

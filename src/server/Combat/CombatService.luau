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
	if type(info.damage) ~= "number" then
		warn(`[CombatService] Ataque sem configuração em CombatDamage.Kinds: {kind}`)
		return
	end

	CombatCore.beginAttack(attacker, kind)
	local spec = CombatDamage.attackSpec(kind, scale)
	spec.blockFactor = StyleConfig.Combat.BlockFactor or CombatDamage.BlockFactor

	CombatCore.activate(attacker, spec, {
		allowPlayers = StyleConfig.Combat.PvP ~= false,
		lineOfSight = true,
		maxTargets = 4,
	})
end

return CombatService

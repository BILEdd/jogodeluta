--!strict
-- Ponte do resolvedor historico para o NUCLEO UNICO (Shared/Combat/CombatCore).
-- Mantem as funcoes publicas antigas para os golpes, mas toda a logica de
-- hitbox, alvo, dano, stun, knockback e lancamento vive no CombatCore.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatCore = require(Shared.Combat.CombatCore)
local CombatDamage = require(Shared.Combat.CombatDamage)

local CombatResolver = {}

CombatResolver.queryBox = CombatCore.queryBox
CombatResolver.queryRadius = CombatCore.queryRadius
CombatResolver.findBestTarget = CombatCore.findBestTarget
CombatResolver.tryCounter = CombatCore.tryCounter
CombatResolver.isBlockedByGuard = CombatCore.isBlockedByGuard
CombatResolver.reportBlocked = CombatCore.reportBlocked
CombatResolver.launch = CombatCore.launch
CombatResolver.applyStun = CombatCore.applyStun

function CombatResolver.applyHit(attacker: Model, target: Model, spec: { [string]: any }): (boolean, boolean, boolean)
	local hitSpec = table.clone(spec)
	local info = CombatDamage.get(spec.kind or "")
	if hitSpec.damage == nil and info.damage then hitSpec.damage = info.damage end
	if hitSpec.stun == nil and info.stun then hitSpec.stun = info.stun end
	if hitSpec.knockback == nil and info.knockback then hitSpec.knockback = info.knockback end
	if hitSpec.lift == nil and info.lift then hitSpec.lift = info.lift end
	return CombatCore.applyHit(attacker, target, hitSpec)
end

function CombatResolver.resolveArea(attacker: Model, boxCFrame: CFrame, boxSize: Vector3, spec: { [string]: any }, opts: { [string]: any }?): number
	return CombatCore.resolveArea(attacker, boxCFrame, boxSize, spec, opts)
end

function CombatResolver.resolveRadius(attacker: Model, origin: Vector3, radius: number, spec: { [string]: any }, opts: { [string]: any }?): number
	return CombatCore.resolveRadius(attacker, origin, radius, spec, opts)
end

return CombatResolver

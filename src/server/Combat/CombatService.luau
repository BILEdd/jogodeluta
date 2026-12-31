--!strict
-- Adaptador das técnicas do estilo para o resolvedor comum.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleConfig = require(Shared.Config.StyleConfig)
local CombatResolver = require(script.Parent.Parent.Services.CombatResolver)

local CombatService = {}

function CombatService.strike(player: Player, attacker: Model, kind: string, scale: number?)
	local info = (StyleConfig.Combat :: any)[kind]
	local root = attacker:FindFirstChild("HumanoidRootPart")
	if not (info and root and root:IsA("BasePart")) then return end

	local forward = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	if forward.Magnitude < 0.01 then return end
	forward = forward.Unit

	local range = info.range or 8
	local box = CFrame.lookAt(root.Position + forward * (range * 0.5), root.Position + forward)
	local spec = {
		damage = info.damage * (scale or 1),
		stun = info.stun or 0.25,
		knockback = info.knock or 0,
		lift = info.lift or 0,
		kind = kind,
		breakBlock = info.breaksBlock == true,
		blockFactor = StyleConfig.Combat.BlockFactor or 0.2,
	}
	CombatResolver.resolveArea(attacker, box, Vector3.new(math.max(4.5, range * 0.7), 10, range), spec, {
		direction = forward,
		minDot = info.cone or 0,
		maxVertical = 6,
		maxDistance = range + 1,
		allowPlayers = StyleConfig.Combat.PvP ~= false,
		lineOfSight = true,
	})
end

return CombatService

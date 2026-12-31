--!strict
-- Hitbox e dano, só no servidor.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleConfig = require(Shared.Config.StyleConfig)
local Remotes = require(Shared.Remotes.PulsoRemotes)
local DummyService = require(script.Parent.Parent.Services.DummyService)

local CombatService = {}

local function targets(attacker: Model): { Model }
	local list: { Model } = {}
	if StyleConfig.Combat.PvP then
		for _, p in Players:GetPlayers() do
			if p.Character and p.Character ~= attacker then
				table.insert(list, p.Character)
			end
		end
	end
	for _, m in CollectionService:GetTagged("PulsoDummy") do
		if m:IsA("Model") then
			table.insert(list, m)
		end
	end
	return list
end

-- não acerta através de paredes
local function visible(from: Vector3, to: Vector3, ignore: { Instance }): boolean
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	params.RespectCanCollide = true
	return workspace:Raycast(from, to - from, params) == nil
end

function CombatService.strike(player: Player, attacker: Model, kind: string, scale: number?)
	local info = (StyleConfig.Combat :: any)[kind]
	local root = attacker:FindFirstChild("HumanoidRootPart")
	if not (info and root and root:IsA("BasePart")) then
		return
	end
	local forward = (root.CFrame.LookVector * Vector3.new(1, 0, 1))
	forward = if forward.Magnitude > 0.01 then forward.Unit else Vector3.new(0, 0, -1)
	local candidates = targets(attacker)
	local ignore: { Instance } = { attacker }
	for _, c in candidates do
		table.insert(ignore, c)
	end

	for _, victim in candidates do
		local humanoid = victim:FindFirstChildOfClass("Humanoid")
		local other = victim:FindFirstChild("HumanoidRootPart")
		if not (humanoid and other and other:IsA("BasePart")) or humanoid.Health <= 0 then
			continue
		end
		local delta = other.Position - root.Position
		local flat = delta * Vector3.new(1, 0, 1)
		if flat.Magnitude > info.range or math.abs(delta.Y) > 6 then
			continue
		end
		if flat.Magnitude > 1.5 and forward:Dot(flat.Unit) < info.cone then
			continue
		end
		if not visible(root.Position, other.Position, ignore) then
			continue
		end

		-- O Counter pode interceptar ataques comuns (M1 e habilidades deste serviço)
		-- antes de o dano ser aplicado. Os golpes Starter/Ender/Extender também
		-- chamam a mesma BindableFunction nos próprios scripts de servidor.
		local counter = game:GetService("ServerStorage"):FindFirstChild("TentarContraAtaque")
		if counter and counter:IsA("BindableFunction") then
			local ok, intercepted = pcall(function()
				return counter:Invoke(attacker, victim)
			end)
			if ok and intercepted == true then
				continue
			elseif not ok then
				warn("[CombatService] Counter falhou: " .. tostring(intercepted))
			end
		end

		local blocked = false
		if victim:GetAttribute("Blocking") and not info.breaksBlock then
			blocked = other.CFrame.LookVector:Dot(-forward) > 0.2
		end
		local damage = info.damage * (scale or 1) * (if blocked then StyleConfig.Combat.BlockFactor else 1)
		local knock = forward * (if blocked then 4 else info.knock) + Vector3.new(0, if blocked then 0 else info.lift or 0, 0)

		if CollectionService:HasTag(victim, "PulsoDummy") then
			DummyService.hit(player, damage, knock)
		else
			humanoid:TakeDamage(damage)
			if not blocked then
				victim:SetAttribute("StunUntil", workspace:GetServerTimeNow() + info.stun)
				victim:SetAttribute("Blocking", false)
			end
		end

		-- Os ataques Combo Starter/Ender leem este carimbo para detectar a janela
		-- de combo. Só um acerto não bloqueado abre a continuação.
		if not blocked then
			attacker:SetAttribute("UltimoAcertoEm", workspace:GetServerTimeNow())
		end

		Remotes.get("Event"):FireAllClients("Hit", victim, {
			attacker = attacker, kind = kind, damage = math.floor(damage + 0.5), blocked = blocked, knock = knock,
		})
	end
end

return CombatService

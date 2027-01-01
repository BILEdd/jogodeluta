--!strict
-- PADRAO UNICO DE LUTADOR. Player e Dummy recebem as mesmas regras de
-- Humanoid, hurtbox e deteccao. O Dummy so acrescenta vida de treino e ponto de origem.
local CollectionService = game:GetService("CollectionService")

local CombatFighter = {}

CombatFighter.PlayerHealth = 100
CombatFighter.DummyHealth = 100
CombatFighter.DummyTag = "PulsoDummy"

local homes: { [Model]: CFrame } = {}

local function humanoidOf(model: Model): Humanoid?
	return model:FindFirstChildOfClass("Humanoid")
end

local function rootOf(model: Model): BasePart?
	local root = model:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

function CombatFighter.isDummy(model: Model): boolean
	return CollectionService:HasTag(model, CombatFighter.DummyTag) or model:GetAttribute("Dummy") == true
end

function CombatFighter.rememberHome(model: Model)
	local root = rootOf(model)
	if root then
		homes[model] = root.CFrame
		model:SetAttribute("DummyHome", true)
	end
end

function CombatFighter.homeOf(model: Model): CFrame?
	return homes[model]
end

function CombatFighter.clearHome(model: Model)
	homes[model] = nil
end

-- Hurtbox: o corpo inteiro entra na consulta de hitbox, sem empurrar o atacante no Dummy.
local function applyHurtbox(model: Model, dummy: boolean)
	for _, inst in model:GetDescendants() do
		if inst:IsA("BasePart") then
			inst.CanQuery = true
			if dummy and inst.Name ~= "HumanoidRootPart" then
				inst.CanCollide = false
				inst.CanTouch = false
			end
		end
	end
	local root = rootOf(model)
	if root then
		root.CanQuery = true
		if dummy then
			-- o root precisa colidir para o Dummy nao atravessar o chao ao reagir
			root.CanCollide = true
		end
	end
end

function CombatFighter.applyPlayer(model: Model)
	local humanoid = humanoidOf(model)
	if not humanoid then
		return
	end
	humanoid.MaxHealth = CombatFighter.PlayerHealth
	if humanoid.Health > humanoid.MaxHealth or humanoid.Health <= 0 then
		humanoid.Health = humanoid.MaxHealth
	end
	humanoid.BreakJointsOnDeath = false
	model:SetAttribute("CombatFighter", true)
	applyHurtbox(model, false)
end

function CombatFighter.applyDummy(model: Model)
	local humanoid = humanoidOf(model)
	if not humanoid then
		return
	end
	humanoid.MaxHealth = CombatFighter.DummyHealth
	humanoid.Health = CombatFighter.DummyHealth
	humanoid.RequiresNeck = false
	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0
	humanoid.JumpHeight = 0
	humanoid.AutoRotate = false
	humanoid.BreakJointsOnDeath = false
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	model:SetAttribute("Dummy", true)
	model:SetAttribute("DummyMaxHealth", CombatFighter.DummyHealth)
	model:SetAttribute("CombatFighter", true)
	applyHurtbox(model, true)

	local root = rootOf(model)
	if root then
		root.Anchored = true
		CombatFighter.rememberHome(model)
	end
	if not CollectionService:HasTag(model, CombatFighter.DummyTag) then
		CollectionService:AddTag(model, CombatFighter.DummyTag)
	end
end

function CombatFighter.restoreDummy(model: Model)
	local humanoid = humanoidOf(model)
	local root = rootOf(model)
	local home = homes[model]
	if humanoid then
		humanoid.Health = humanoid.MaxHealth
		humanoid.WalkSpeed = 0
	end
	if root then
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		if home then
			root.CFrame = home
		end
		root.Anchored = true
	end
	model:SetAttribute("StunUntil", 0)
	model:SetAttribute("Atordoado", nil)
	model:SetAttribute("Blocking", false)
end

return CombatFighter

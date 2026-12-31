--!strict
-- PADRAO UNICO DE DUMMY. Todo dummy (fixo e atacante) usa estas regras:
-- vida, colisao, hurtbox e requisitos do Humanoid. Nada de valores soltos por servico.
local CombatDummy = {}

CombatDummy.MaxHealth = 200
CombatDummy.RequiresNeck = false   -- dummy nao tem pescoco articulado; evita falha de colisao

function CombatDummy.apply(model: Model)
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end
	humanoid.MaxHealth = CombatDummy.MaxHealth
	humanoid.Health = CombatDummy.MaxHealth
	humanoid.RequiresNeck = CombatDummy.RequiresNeck
	humanoid.AutoRotate = false
	model:SetAttribute("Dummy", true)
	model:SetAttribute("DummyMaxHealth", CombatDummy.MaxHealth)

	local root = model:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		root.Anchored = true
		root.CanCollide = false
	end
	-- Hurtbox: todas as partes do corpo recebem dano e nao empurram o atacante.
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			part.CanCollide = false
			part.CanTouch = false
		end
	end
end

return CombatDummy

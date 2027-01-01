--!strict
-- Compatibilidade: o padrao de Dummy agora vive em CombatFighter.
local CombatFighter = require(script.Parent:WaitForChild("CombatFighter"))

local CombatDummy = {}

CombatDummy.MaxHealth = CombatFighter.DummyHealth
CombatDummy.RequiresNeck = false

function CombatDummy.apply(model: Model)
	CombatFighter.applyDummy(model)
end

return CombatDummy

--!strict
-- Compatibilidade: qualquer controlador antigo que ainda carregue CombatHUD
-- passa a usar o HUD minimalista atual. Evita que a interface antiga seja recriada.
local ModernHUD = require(script.Parent:WaitForChild("HUD"))

local CombatHUD = {}

function CombatHUD.init(callbacks)
	local playerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
	local legacy = playerGui:FindFirstChild("PulsoCombatHUD")
	if legacy then
		legacy:Destroy()
	end
	return ModernHUD.init(callbacks)
end

function CombatHUD.message(...)
	return ModernHUD.message(...)
end

function CombatHUD.flash(...)
	return ModernHUD.flash(...)
end

function CombatHUD.update(...)
	return ModernHUD.update(...)
end

function CombatHUD.charge(...)
	return ModernHUD.charge(...)
end

function CombatHUD.togglePanel(...)
	return ModernHUD.togglePanel(...)
end

function CombatHUD.setQualityText(...)
	return ModernHUD.setQualityText(...)
end

return CombatHUD

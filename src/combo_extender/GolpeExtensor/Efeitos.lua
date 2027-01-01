-- Efeitos do golpe (somente cliente). O visual fica em Shared/Effects/AstralGolpe.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Effects"):WaitForChild("AstralKit"))
local criar = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Effects"):WaitForChild("AstralGolpe"))

return criar(require(script.Parent.Config), "Extender", Kit.folder())

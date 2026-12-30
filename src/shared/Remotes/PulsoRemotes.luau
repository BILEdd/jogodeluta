--!strict
-- Request: cliente -> servidor (pedido). Event: servidor -> todos. State: servidor -> dono.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local NAMES = { "Request", "Event", "State" }

local function folder(): Instance
	if RunService:IsServer() then
		local existing = ReplicatedStorage:FindFirstChild("PulsoAstralRemotes")
		if existing then
			return existing
		end
		local f: Instance = Instance.new("Folder")
		f.Name = "PulsoAstralRemotes"
		for _, name in NAMES do
			local remote = Instance.new("RemoteEvent")
			remote.Name = name
			remote.Parent = f
		end
		f.Parent = ReplicatedStorage
		return f
	end
	return ReplicatedStorage:WaitForChild("PulsoAstralRemotes")
end

local Remotes = {}

function Remotes.get(name: string): RemoteEvent
	return folder():WaitForChild(name) :: RemoteEvent
end

return Remotes

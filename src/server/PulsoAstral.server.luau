--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Remotes.PulsoRemotes)
Remotes.get("Request")

local Services = script.Parent.Services
local ArenaService = require(Services.ArenaService)
local CombatService = require(Services.CombatService)
local DummyService = require(Services.DummyService)

ArenaService.build()
CombatService.start()
task.spawn(DummyService.spawn, DummyService.defaultSpot())

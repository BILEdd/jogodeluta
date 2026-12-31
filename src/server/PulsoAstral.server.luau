--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Remotes.PulsoRemotes)
Remotes.get("Request") -- cria os remotes antes de tudo

local Services = script.Parent.Services
local ArenaService = require(Services.ArenaService)
local AbilityService = require(Services.AbilityService)
local DummyService = require(Services.DummyService)
local TrainingDummyService = require(Services.TrainingDummyService)

ArenaService.build()
AbilityService.start()
task.spawn(DummyService.spawn, DummyService.defaultSpot())
TrainingDummyService.start()

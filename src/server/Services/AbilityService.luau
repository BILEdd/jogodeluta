--!strict
-- Autoridade sobre estados, energia e recargas. O cliente só pede.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleConfig = require(Shared.Config.StyleConfig)
local AnimationData = require(Shared.Config.AnimationData)
local Remotes = require(Shared.Remotes.PulsoRemotes)
local StyleService = require(script.Parent.StyleService)
local DummyService = require(script.Parent.DummyService)

type State = {
	energy: number,
	stamp: number,
	busyUntil: number,
	cooldowns: { [string]: number },
	combo: number,
	comboUntil: number,
	chargeStart: number?,
	token: number, -- muda ao morrer/desequipar para cancelar tarefas pendentes
	lastRequest: number,
}

local AbilityService = {}
local states: { [Player]: State } = {}

local eventRemote: RemoteEvent
local stateRemote: RemoteEvent

local function now(): number
	return workspace:GetServerTimeNow()
end

local function get(player: Player): State
	local s = states[player]
	if not s then
		local created: State = { energy = StyleConfig.EnergyMax, stamp = now(), busyUntil = 0, cooldowns = {},
			combo = 0, comboUntil = 0, chargeStart = nil, token = 0, lastRequest = 0 }
		states[player] = created
		return created
	end
	return s
end

local function regen(s: State)
	local t = now()
	s.energy = math.min(StyleConfig.EnergyMax, s.energy + (t - s.stamp) * StyleConfig.EnergyRegen)
	s.stamp = t
end

local function sync(player: Player, reason: string?)
	local s = get(player)
	regen(s)
	stateRemote:FireClient(player, {
		equipped = StyleService.isEquipped(player),
		energy = s.energy,
		cooldowns = table.clone(s.cooldowns),
		reason = reason,
	})
end

local function broadcast(kind: string, character: Model, data: { [string]: any }?)
	eventRemote:FireAllClients(kind, character, data or {})
end

local function registerLater(player: Player, ability: string, delayTime: number)
	local s = get(player)
	local token = s.token
	task.delay(delayTime, function()
		local _, root = StyleService.alive(player)
		if root and s.token == token and StyleService.isEquipped(player) then
			DummyService.register(player, root, ability, (StyleConfig.Range :: any)[ability])
		end
	end)
end

local function spend(s: State, ability: string): string?
	local info = (StyleConfig.Abilities :: any)[ability]
	regen(s)
	if now() < s.busyUntil then
		return "Aguarde o movimento terminar"
	end
	if now() < (s.cooldowns[ability] or 0) then
		return info.name .. " em recarga"
	end
	if s.energy < info.cost then
		return "Energia insuficiente"
	end
	s.energy -= info.cost
	s.cooldowns[ability] = now() + info.cooldown
	return nil
end

local function cancel(s: State)
	s.token += 1
	s.chargeStart = nil
	s.busyUntil = 0
end

local handlers: { [string]: (Player, State, Model) -> string? } = {}

function handlers.Equip(player: Player, s: State, character: Model): string?
	if StyleService.isEquipped(player) then
		return nil
	end
	if not StyleService.equip(player) then
		return "Este estilo precisa de um personagem R15"
	end
	s.busyUntil = now() + StyleConfig.EquipLock
	broadcast("Equip", character)
	return nil
end

function handlers.Unequip(player: Player, s: State, character: Model): string?
	cancel(s)
	StyleService.unequip(player)
	broadcast("Unequip", character)
	return nil
end

function handlers.Pulse(player: Player, s: State, character: Model): string?
	local err = spend(s, "Pulse")
	if err then
		return err
	end
	s.combo = if now() < s.comboUntil then (s.combo % 3) + 1 else 1
	s.comboUntil = now() + StyleConfig.ComboWindow
	local anim = AnimationData["Pulse" .. s.combo]
	s.busyUntil = now() + anim.markers.impact + 0.18
	broadcast("Pulse", character, { combo = s.combo })
	registerLater(player, "Pulse", anim.markers.impact)
	return nil
end

function handlers.ChargeStart(player: Player, s: State, character: Model): string?
	local err = spend(s, "Charge")
	if err then
		return err
	end
	local start = now()
	s.chargeStart = start
	s.busyUntil = math.huge
	broadcast("ChargeStart", character)
	local token = s.token
	task.delay(StyleConfig.ChargeMax, function()
		if s.token == token and s.chargeStart == start then
			handlers.ChargeRelease(player, s, character)
			sync(player)
		end
	end)
	return nil
end

function handlers.ChargeRelease(player: Player, s: State, character: Model): string?
	local start = s.chargeStart
	if not start then
		return nil
	end
	local held = now() - start
	s.chargeStart = nil
	if held < StyleConfig.ChargeMin then
		-- soltou cedo demais: cancela e devolve a energia
		s.busyUntil = now() + 0.2
		s.energy = math.min(StyleConfig.EnergyMax, s.energy + StyleConfig.Abilities.Charge.cost)
		s.cooldowns.Charge = now() + 0.5
		broadcast("ChargeCancel", character)
		return nil
	end
	local impact = AnimationData.Release.markers.impact
	s.busyUntil = now() + AnimationData.Release.length
	s.cooldowns.Charge = now() + StyleConfig.Abilities.Charge.cooldown
	broadcast("Release", character, { power = math.clamp(held / StyleConfig.ChargeMax, 0, 1) })
	registerLater(player, "Charge", impact)
	return nil
end

function handlers.Special(player: Player, s: State, character: Model): string?
	local err = spend(s, "Special")
	if err then
		return err
	end
	s.busyUntil = now() + AnimationData.Special.length
	broadcast("Special", character)
	registerLater(player, "Special", AnimationData.Special.markers.impact)
	return nil
end

local function watch(player: Player)
	local function onCharacter(character: Model)
		local s = get(player)
		cancel(s)
		s.energy = StyleConfig.EnergyMax
		s.cooldowns = {}
		StyleService.unequip(player)
		local humanoid = character:WaitForChild("Humanoid", 10)
		if humanoid and humanoid:IsA("Humanoid") then
			humanoid.Died:Connect(function()
				cancel(s)
				StyleService.unequip(player)
				broadcast("Unequip", character)
				sync(player)
			end)
		end
		sync(player)
	end
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then
		task.spawn(onCharacter, player.Character)
	end
end

function AbilityService.start()
	eventRemote = Remotes.get("Event")
	stateRemote = Remotes.get("State")

	Remotes.get("Request").OnServerEvent:Connect(function(player: Player, action: unknown)
		if type(action) ~= "string" then
			return
		end
		local s = get(player)
		if action == "Sync" then
			sync(player)
			return
		end
		-- limite simples de taxa; soltar a carga nunca é descartado
		if action ~= "ChargeRelease" and os.clock() - s.lastRequest < 0.1 then
			return
		end
		s.lastRequest = os.clock()

		local handler = handlers[action]
		local character = StyleService.alive(player)
		if not handler or not character then
			return
		end
		if action ~= "Equip" and not StyleService.isEquipped(player) then
			return
		end
		sync(player, handler(player, s, character))
	end)

	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		states[player] = nil
	end)
end

return AbilityService

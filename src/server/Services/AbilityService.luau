--!strict
-- Autoridade sobre estados, energia e recargas. O cliente só pede.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleConfig = require(Shared.Config.StyleConfig)
local StyleCatalog = require(Shared.Config.StyleCatalog)
local AnimationData = require(Shared.Config.AnimationData)
local Remotes = require(Shared.Remotes.PulsoRemotes)
local StyleService = require(script.Parent.StyleService)
local CombatService = require(script.Parent.Parent.Combat.CombatService)
local CombatFighter = require(Shared.Combat.CombatFighter)
local GravityCombat = require(script.Parent.GravityCombat)

type State = {
	energy: number,
	stamp: number,
	busyUntil: number,
	cooldowns: { [string]: number },
	combo: number,
	comboUntil: number,
	chargeStart: number?,
	token: number, -- muda ao morrer/desequipar para cancelar tarefas pendentes
	lastRequest: { [string]: number },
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
			combo = 0, comboUntil = 0, chargeStart = nil, token = 0, lastRequest = {} }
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
		style = StyleService.styleId(player),
		energy = s.energy,
		cooldowns = table.clone(s.cooldowns),
		reason = reason,
	})
end

local function broadcast(kind: string, character: Model, data: { [string]: any }?)
	eventRemote:FireAllClients(kind, character, data or {})
end

local function stunned(character: Model): boolean
	local untilTime = character:GetAttribute("StunUntil")
	return type(untilTime) == "number" and now() < untilTime
end

local function strikeLater(player: Player, kind: string, delayTime: number, scale: number?)
	local s = get(player)
	local token = s.token
	task.delay(delayTime, function()
		local character = StyleService.alive(player)
		if character and s.token == token and StyleService.isEquipped(player) then
			CombatService.strike(player, character, kind, scale)
		end
	end)
end

local function styleOf(player: Player): any
	return StyleService.config(player)
end

local function spend(player: Player, s: State, ability: string): string?
	local info = (styleOf(player).Abilities :: any)[ability]
	if not info then
		return "Esta habilidade não pertence a este estilo"
	end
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

-- levar um golpe interrompe o que estava em andamento
local function interrupt(player: Player, character: Model)
	local s = get(player)
	local charging = s.chargeStart ~= nil
	cancel(s)
	s.combo = 0
	if charging then
		broadcast("ChargeCancel", character)
	end
	sync(player)
end

local handlers: { [string]: (Player, State, Model) -> string? } = {}

function handlers.Equip(player: Player, s: State, character: Model): string?
	if StyleService.isEquipped(player) then
		return nil
	end
	if not StyleService.equip(player) then
		return "Este estilo precisa de um personagem R15"
	end
	s.busyUntil = now() + (styleOf(player).EquipLock or StyleConfig.EquipLock)
	broadcast("Equip", character, { style = StyleService.styleId(player) })
	return nil
end

local function gravityMove(player: Player, s: State, character: Model, ability: string, runner: (Player, Model) -> boolean): string?
	if StyleService.styleId(player) ~= "MantoNulo" then
		return "Esta habilidade não pertence a este estilo"
	end
	local err = spend(player, s, ability)
	if err then
		return err
	end
	s.busyUntil = now() + 0.55
	broadcast(ability, character)
	task.spawn(function()
		runner(player, character)
	end)
	return nil
end

function handlers.Arrasto(player: Player, s: State, character: Model): string?
	return gravityMove(player, s, character, "Arrasto", GravityCombat.arrasto)
end

function handlers.Cratera(player: Player, s: State, character: Model): string?
	return gravityMove(player, s, character, "Cratera", GravityCombat.cratera)
end

function handlers.Orbe(player: Player, s: State, character: Model): string?
	return gravityMove(player, s, character, "Orbe", GravityCombat.orbe)
end

function handlers.Colapso(player: Player, s: State, character: Model): string?
	local err = gravityMove(player, s, character, "Colapso", GravityCombat.colapso)
	if not err then
		s.busyUntil = now() + 3.6
	end
	return err
end

function handlers.Unequip(player: Player, s: State, character: Model): string?
	cancel(s)
	StyleService.unequip(player)
	broadcast("Unequip", character)
	return nil
end

function handlers.Pulse(player: Player, s: State, character: Model): string?
	if now() < s.busyUntil or spend(player, s, "Pulse") then
		return nil -- o cliente repete enquanto o botão estiver pressionado
	end
	s.combo = if now() < s.comboUntil then (s.combo % 4) + 1 else 1
	local anim = AnimationData["Pulse" .. s.combo]
	local impact = anim.markers.impact
	local recovery = if s.combo == 4 then (styleOf(player).ComboRecovery or StyleConfig.ComboRecovery) else 0.13
	s.busyUntil = now() + impact + recovery
	s.comboUntil = s.busyUntil + StyleConfig.ComboWindow
	broadcast("Pulse", character, { combo = s.combo })
	strikeLater(player, "Pulse" .. s.combo, impact)
	return nil
end

function handlers.ChargeStart(player: Player, s: State, character: Model): string?
	local err = spend(player, s, "Charge")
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
	s.cooldowns.Charge = now() + StyleConfig.Abilities.Charge.cooldown
	local window = StyleConfig.FlashWindow
	if held >= window[1] and held <= window[2] then
		s.busyUntil = now() + AnimationData.BlackFlash.length
		broadcast("BlackFlash", character)
		strikeLater(player, "Flash", AnimationData.BlackFlash.markers.impact)
	else
		local scale = 1 + 0.5 * math.clamp(held / StyleConfig.ChargeMax, 0, 1)
		local marks = AnimationData.Release.markers
		s.busyUntil = now() + AnimationData.Release.length
		broadcast("Release", character)
		strikeLater(player, "Punch", marks.impact, scale)
		strikeLater(player, "Echo", marks.echo, scale) -- o segundo impacto, atrasado
	end
	return nil
end

function handlers.Special(player: Player, s: State, character: Model): string?
	local err = spend(player, s, "Special")
	if err then
		return err
	end
	s.busyUntil = now() + AnimationData.Special.length
	broadcast("Special", character)
	for i = 1, 8 do
		strikeLater(player, "Rush", AnimationData.Special.markers["h" .. i])
	end
	strikeLater(player, "Upper", AnimationData.Special.markers.impact)
	return nil
end

function handlers.Dash(player: Player, s: State, character: Model): string?
	local err = spend(player, s, "Dash")
	if err then
		return err
	end
	s.busyUntil = now() + 0.25
	broadcast("Dash", character)
	return nil
end

function handlers.BlockStart(player: Player, s: State, character: Model): string?
	if spend(player, s, "Block") then
		return nil
	end
	s.busyUntil = math.huge
	character:SetAttribute("Blocking", true)
	broadcast("BlockStart", character)
	return nil
end

function handlers.BlockEnd(player: Player, s: State, character: Model): string?
	if character:GetAttribute("Blocking") then
		character:SetAttribute("Blocking", false)
		s.busyUntil = now()
		broadcast("BlockEnd", character)
	end
	return nil
end

-- velocidade de caminhada conforme o estado (atordoamento vale até para quem está sem luva)
local function updateSpeeds()
	for player, s in states do
		local character = StyleService.alive(player)
		if not character then
			continue
		end
		local isStunned = stunned(character)
		if not (isStunned or StyleService.isEquipped(player) or character:GetAttribute("Slowed")) then
			continue
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid") :: Humanoid
		local saved = character:GetAttribute("BaseSpeed")
		-- atordoado, o WalkSpeed está em 0: a velocidade real é a que o CombatCore guardou
		local original = character:GetAttribute("CombatSavedWalkSpeed")
		local base: number = if type(saved) == "number" then saved
			elseif type(original) == "number" then original else humanoid.WalkSpeed
		character:SetAttribute("BaseSpeed", base)
		local factor = if isStunned then 0
			elseif character:GetAttribute("Blocking") or s.chargeStart then 0.35
			elseif now() < s.busyUntil then 0.55
			else 1
		humanoid.WalkSpeed = base * factor
		character:SetAttribute("Slowed", factor < 1)
	end
end

local function watch(player: Player)
	local function onCharacter(character: Model)
		local s = get(player)
		cancel(s)
		s.energy = StyleConfig.EnergyMax
		s.cooldowns = {}
		StyleService.unequip(player)
		character:GetAttributeChangedSignal("StunUntil"):Connect(function()
			interrupt(player, character)
		end)
		CombatFighter.applyPlayer(character)
		local humanoid = character:WaitForChild("Humanoid", 10)
		if humanoid and humanoid:IsA("Humanoid") then
			CombatFighter.applyPlayer(character)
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

	Remotes.get("Request").OnServerEvent:Connect(function(player: Player, action: unknown, extra: unknown)
		if type(action) ~= "string" then
			return
		end
		if action == "Equip" then
			StyleService.setPendingStyle(player, if type(extra) == "string" then extra else StyleCatalog.Default)
		end
		local s = get(player)
		if action == "Sync" then
			if os.clock() - (s.lastRequest.Sync or 0) < 1 then
				return
			end
			s.lastRequest.Sync = os.clock()
			sync(player)
			return
		end
		local handler = handlers[action]
		local character = StyleService.alive(player)
		if not handler or not character then
			return
		end
		-- limite por ação; soltar carga/defesa nunca é descartado, mas só age se houver o que soltar
		local release = action == "ChargeRelease" or action == "BlockEnd"
		if release then
			if (action == "ChargeRelease" and not s.chargeStart) or (action == "BlockEnd" and not character:GetAttribute("Blocking")) then
				return
			end
		else
			local gap = if action == "Equip" or action == "Unequip" then 1 else 0.09
			if os.clock() - (s.lastRequest[action] or 0) < gap then
				return
			end
			s.lastRequest[action] = os.clock()
		end
		if action ~= "Equip" and not StyleService.isEquipped(player) then
			return
		end
		if action ~= "Equip" and action ~= "Unequip" and stunned(character) then
			return
		end
		sync(player, handler(player, s, character))
	end)

	RunService.Heartbeat:Connect(updateSpeeds)
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		states[player] = nil
	end)
end

return AbilityService

--!strict
-- Autoridade do combate: entrada, combo, bloqueio, dash, recargas e hitboxes.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatConfig = require(Shared.Config.CombatConfig)
local StyleService = require(script.Parent.StyleService)
local DummyService = require(script.Parent.DummyService)
local Remotes = require(Shared.Remotes.PulsoRemotes)

type State = {
	energy: number, stamp: number, busyUntil: number,
	cooldowns: { [string]: number }, combo: number, comboUntil: number,
	blocking: boolean, walkSpeedBeforeBlock: number?, lastDash: number, lastRequest: number,
	token: number, attackQueued: boolean,
}

local CombatService = {}
local states: { [Player]: State } = {}
local eventRemote: RemoteEvent
local stateRemote: RemoteEvent

local function now(): number return workspace:GetServerTimeNow() end

local function stateFor(player: Player): State
	local current = states[player]
	if current then return current end
	local created: State = {
		energy = CombatConfig.Energy.Max, stamp = now(), busyUntil = 0, cooldowns = {},
		combo = 0, comboUntil = 0, blocking = false, walkSpeedBeforeBlock = nil, lastDash = 0, lastRequest = 0,
		token = 0, attackQueued = false,
	}
	states[player] = created
	return created
end

local function regenerate(state: State)
	local t = now()
	state.energy = math.min(CombatConfig.Energy.Max, state.energy + (t - state.stamp) * CombatConfig.Energy.RegenPerSecond)
	state.stamp = t
end

local function sync(player: Player, reason: string?)
	local state = stateFor(player)
	regenerate(state)
	stateRemote:FireClient(player, {
		equipped = StyleService.isEquipped(player), energy = state.energy,
		cooldowns = table.clone(state.cooldowns), blocking = state.blocking, reason = reason,
	})
end

local function broadcast(kind: string, character: Model, data: { [string]: any }?)
	eventRemote:FireAllClients(kind, character, data or {})
end

local function alive(player: Player): (Model?, Humanoid?, BasePart?)
	local character, root = StyleService.alive(player)
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not (character and humanoid and root) then return nil, nil, nil end
	return character, humanoid, root
end

local function stopBlock(_player: Player, character: Model, state: State)
	if not state.blocking then return end
	state.blocking = false
	character:SetAttribute("CombatBlocking", false)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid and state.walkSpeedBeforeBlock then
		humanoid.WalkSpeed = state.walkSpeedBeforeBlock
	end
	state.walkSpeedBeforeBlock = nil
	broadcast("BlockEnd", character)
end

local stunSerial: { [Model]: number } = {}

local function applyHitstun(target: Model, humanoid: Humanoid, duration: number)
	local targetPlayer = Players:GetPlayerFromCharacter(target)
	local targetState = targetPlayer and stateFor(targetPlayer) or nil
	if targetState then
		if targetState.blocking then stopBlock(targetPlayer :: Player, target, targetState) end
		targetState.busyUntil = math.max(targetState.busyUntil, now() + duration)
	end

	local savedSpeed = target:GetAttribute("CombatStunSavedWalkSpeed")
	if type(savedSpeed) ~= "number" then
		savedSpeed = humanoid.WalkSpeed
		target:SetAttribute("CombatStunSavedWalkSpeed", savedSpeed)
		target:SetAttribute("CombatStunSavedJumpPower", humanoid.JumpPower)
	end
	local serial = (stunSerial[target] or 0) + 1
	stunSerial[target] = serial
	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0
	task.delay(duration, function()
		if stunSerial[target] ~= serial or not target.Parent or not humanoid.Parent then return end
		local restore = target:GetAttribute("CombatStunSavedWalkSpeed")
		local restoreJump = target:GetAttribute("CombatStunSavedJumpPower")
		if type(restore) == "number" then humanoid.WalkSpeed = restore end
		if type(restoreJump) == "number" then humanoid.JumpPower = restoreJump end
		target:SetAttribute("CombatStunSavedWalkSpeed", nil)
		target:SetAttribute("CombatStunSavedJumpPower", nil)
		if targetPlayer then sync(targetPlayer) end
	end)
end

local function isBlockingFacing(targetRoot: BasePart, attackerPosition: Vector3): boolean
	local towardAttacker = attackerPosition - targetRoot.Position
	if towardAttacker.Magnitude < 0.01 then return true end
	return targetRoot.CFrame.LookVector:Dot(towardAttacker.Unit) >= CombatConfig.Block.FrontDot
end

local function applyHit(player: Player, spec: { [string]: any }, actionName: string)
	local character, _, root = alive(player)
	if not (character and root) then return end

	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }

	local parts: { BasePart }
	if spec.radius then
		parts = workspace:GetPartBoundsInRadius(root.Position, spec.radius, params)
	else
		local range = spec.range or 5
		local box = root.CFrame * CFrame.new(0, spec.y or 0, -(range * 0.5 + 1.1))
		parts = workspace:GetPartBoundsInBox(box, Vector3.new(spec.width or 4.5, spec.height or 4.5, range), params)
	end

	local seen: { [Model]: boolean } = {}
	for _, part in parts do
		local target = part:FindFirstAncestorOfClass("Model")
		if target and target ~= character and not seen[target] then
			local humanoid = target:FindFirstChildOfClass("Humanoid")
			local targetRoot = target:FindFirstChild("HumanoidRootPart")
			if humanoid and humanoid.Health > 0 and targetRoot and targetRoot:IsA("BasePart") then
				seen[target] = true
				if CollectionService:HasTag(target, "PulsoDummy") then
					DummyService.hit(player, spec.damage or 4, root.CFrame.LookVector * (spec.launch or 8) + Vector3.new(0, spec.lift or 0, 0))
				elseif target:GetAttribute("CombatBlocking") == true and isBlockingFacing(targetRoot, root.Position) then
					broadcast("Blocked", target, { source = character, action = actionName })
				else
					humanoid:TakeDamage(spec.damage or 4)
					target:SetAttribute("CombatLastHitAt", now())
					applyHitstun(target, humanoid, spec.stun or 0.22)
					broadcast("Hit", target, { source = character, action = actionName })
					if spec.launch and spec.launch > 0 then
						targetRoot.AssemblyLinearVelocity += root.CFrame.LookVector * spec.launch + Vector3.new(0, spec.lift or 0, 0)
					end
				end
			end
		end
	end
end

local function scheduleHit(player: Player, state: State, spec: { [string]: any }, actionName: string)
	local token = state.token
	task.delay(spec.hitAt or 0.15, function()
		local character = alive(player)
		if character and state.token == token and StyleService.isEquipped(player) then
			applyHit(player, spec, actionName)
		end
	end)
end

local function dashVector(root: BasePart, direction: string): Vector3
	if direction == "Back" then return -root.CFrame.LookVector end
	if direction == "Left" then return -root.CFrame.RightVector end
	if direction == "Right" then return root.CFrame.RightVector end
	return root.CFrame.LookVector
end

local function performDash(player: Player, direction: string, state: State, speedOverride: number?)
	local character, _, root = alive(player)
	if not (character and root) then return end
	local speed = speedOverride or (CombatConfig.Dash.Speed :: any)[direction] or CombatConfig.Dash.Speed.Forward
	local velocity = dashVector(root, direction) * speed
	root.AssemblyLinearVelocity = Vector3.new(velocity.X, math.max(root.AssemblyLinearVelocity.Y, 0), velocity.Z)
	broadcast("Dash", character, { direction = direction })
	if not speedOverride then state.lastDash = now() end
end

local function performM1(player: Player, payload: any)
	local state = stateFor(player)
	local character, humanoid = alive(player)
	if not (character and humanoid) or not StyleService.isEquipped(player) or state.blocking then return end

	local stepIndex = if now() <= state.comboUntil then (state.combo % 4) + 1 else 1
	local step = CombatConfig.Combo.Steps[stepIndex]
	local variant = "Normal"
	local spec: { [string]: any } = table.clone(step)
	local animation = step.animation

	if stepIndex == 4 then
		if humanoid.FloorMaterial == Enum.Material.Air then
			variant = "Downslam"
			spec = table.clone(CombatConfig.Combo.Downslam)
			animation = spec.animation
		elseif type(payload) == "table" and payload.jumpHeld == true then
			variant = "Uppercut"
			spec = table.clone(CombatConfig.Combo.Uppercut)
			animation = spec.animation
		end
	end

	state.combo = stepIndex
	state.comboUntil = now() + CombatConfig.Combo.ResetWindow
	state.busyUntil = now() + (spec.lock or step.lock)
	state.attackQueued = false
	broadcast("M1", character, { combo = stepIndex, variant = variant, animation = animation, hitAt = spec.hitAt })
	scheduleHit(player, state, spec, "M1")
end

local function requestM1(player: Player, payload: any)
	local state = stateFor(player)
	if now() < state.busyUntil then
		local remaining = state.busyUntil - now()
		if remaining <= CombatConfig.Combo.BufferWindow and not state.attackQueued then
			state.attackQueued = true
			local token = state.token
			task.delay(remaining + 0.015, function()
				if state.token == token and state.attackQueued then
					state.attackQueued = false
					performM1(player, payload)
				end
			end)
		end
		return
	end
	performM1(player, payload)
end

local function startBlock(player: Player, state: State)
	local character = alive(player)
	if not character or not StyleService.isEquipped(player) or state.blocking or now() < state.busyUntil then return end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end
	state.walkSpeedBeforeBlock = humanoid.WalkSpeed
	humanoid.WalkSpeed = state.walkSpeedBeforeBlock * CombatConfig.Block.WalkSpeedMultiplier
	state.blocking = true
	character:SetAttribute("CombatBlocking", true)
	broadcast("BlockStart", character)
end

local function useDash(player: Player, state: State, payload: any)
	local character = alive(player)
	if not character or not StyleService.isEquipped(player) or state.blocking or now() < state.busyUntil then return end
	if now() - state.lastDash < CombatConfig.Dash.Cooldown then return end
	local direction = if type(payload) == "table" and type(payload.direction) == "string" then payload.direction else "Forward"
	if direction ~= "Forward" and direction ~= "Back" and direction ~= "Left" and direction ~= "Right" then
		direction = "Forward"
	end
	performDash(player, direction, state)
	state.busyUntil = now() + CombatConfig.Dash.Duration
end

local function useSkill(player: Player, state: State, skillId: string)
	local character = alive(player)
	local info = (CombatConfig.Skills :: any)[skillId]
	if not character or not info or not StyleService.isEquipped(player) or state.blocking or now() < state.busyUntil then return end
	regenerate(state)
	if now() < (state.cooldowns[skillId] or 0) then
		sync(player, info.name .. " está em recarga")
		return
	end
	if state.energy < info.cost then
		sync(player, "Energia insuficiente")
		return
	end

	state.energy -= info.cost
	state.cooldowns[skillId] = now() + info.cooldown
	state.busyUntil = now() + info.duration
	if info.kind == "Dash" then performDash(player, "Forward", state, info.dashSpeed) end
	broadcast("Skill", character, { skill = skillId, animation = info.animation, hitAt = info.hitAt })
	scheduleHit(player, state, info, skillId)
	sync(player)
end

local function watch(player: Player)
	local function onCharacter(character: Model)
		local state = stateFor(player)
		state.token += 1
		state.energy = CombatConfig.Energy.Max
		state.stamp = now()
		state.cooldowns = {}
		state.combo = 0
		state.comboUntil = 0
		state.busyUntil = 0
		state.blocking = false
		state.walkSpeedBeforeBlock = nil
		state.lastDash = 0
		state.attackQueued = false
		StyleService.unequip(player)
		character:SetAttribute("CombatBlocking", false)
		local humanoid = character:WaitForChild("Humanoid", 10)
		if humanoid and humanoid:IsA("Humanoid") then
			humanoid.Died:Connect(function()
				state.token += 1
				state.blocking = false
				state.attackQueued = false
				StyleService.unequip(player)
				broadcast("Unequip", character)
				sync(player)
			end)
		end
		sync(player)
	end
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then task.spawn(onCharacter, player.Character) end
end

function CombatService.start()
	eventRemote = Remotes.get("Event")
	stateRemote = Remotes.get("State")
	Remotes.get("Request").OnServerEvent:Connect(function(player: Player, action: unknown, payload: any)
		if type(action) ~= "string" then return end
		local state = stateFor(player)
		if action == "Sync" then sync(player); return end
		if action == "BlockEnd" then
			local character = alive(player)
			if character then stopBlock(player, character, state) end
			return
		end
		if os.clock() - state.lastRequest < 0.035 then return end
		state.lastRequest = os.clock()

		if action == "Equip" then
			local character = alive(player)
			if character and not StyleService.isEquipped(player) then
				if StyleService.equip(player) then broadcast("Equip", character)
				else sync(player, "Este estilo exige um personagem R15") end
			end
		elseif action == "Unequip" then
			local character = alive(player)
			if character then
				stopBlock(player, character, state)
				state.token += 1
				state.attackQueued = false
				StyleService.unequip(player)
				broadcast("Unequip", character)
			end
		elseif not StyleService.isEquipped(player) then
			return
		elseif action == "M1" then
			requestM1(player, payload)
		elseif action == "BlockStart" then
			startBlock(player, state)
		elseif action == "Dash" then
			useDash(player, state, payload)
		elseif action == "Skill1" or action == "Skill2" or action == "Skill3" or action == "Skill4" then
			useSkill(player, state, action)
		end
		sync(player)
	end)

	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do watch(player) end
	Players.PlayerRemoving:Connect(function(player) states[player] = nil end)
end

return CombatService

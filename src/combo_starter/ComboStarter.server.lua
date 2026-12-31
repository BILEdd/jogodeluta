-- COMBO STARTER / EXTENDER: agarrão (arquivo único)
-- Insira este modelo em ServerScriptService e aperte Play.
-- H / R1 (controle) / botão AGARRAR. Ajustes em GolpeAgarrao > Config e Sequencia.
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CombatResolver = require(ServerScriptService:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("CombatResolver"))
local CombatCore = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Combat"):WaitForChild("CombatCore"))
local CombatDamage = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Combat"):WaitForChild("CombatDamage"))

local mod = ReplicatedStorage:WaitForChild("GolpeAgarrao")
local C = require(mod.Config)
local S = require(mod.Sequencia)
local evento = Instance.new("RemoteEvent")
evento.Name, evento.Parent = "Evento", mod
mod.Parent = ReplicatedStorage

local ativos, recargas = {}, {}
local function agora() return workspace:GetServerTimeNow() end

local function vivo(char)
	local h = char and char.Parent and char:FindFirstChildOfClass("Humanoid")
	local r = char and char:FindFirstChild("HumanoidRootPart")
	if h and r and h.Health > 0 then return h, r end
	return nil
end

local function filtro(...)
	local p = RaycastParams.new()
	p.FilterType = Enum.RaycastFilterType.Exclude
	p.FilterDescendantsInstances = { ... }
	p.RespectCanCollide = true
	return p
end

local function noChao(hum, raiz, pos, params)
	local alt = hum.RigType == Enum.HumanoidRigType.R6 and 3 or hum.HipHeight + raiz.Size.Y / 2
	local hit = workspace:Raycast(pos + Vector3.new(0, 2, 0), Vector3.new(0, -60, 0), params)
	return hit and Vector3.new(pos.X, hit.Position.Y + alt, pos.Z) or pos
end

local function preparar(char, lista)
	local hum, raiz = vivo(char)
	local ff = Instance.new("ForceField")
	ff.Name, ff.Visible, ff.Parent = "AgarraoProtecao", false, char
	char:SetAttribute("Atordoado", true)
	-- encerra uma flutuação do Extender, se houver
	char:SetAttribute("ExtensorSeq", (char:GetAttribute("ExtensorSeq") or 0) + 1)
	char:SetAttribute("ExtSuspenso", nil)
	for _, n in { "ExtVel", "ExtAtt" } do
		local o = raiz:FindFirstChild(n)
		if o then o:Destroy() end
	end
	local npc = Players:GetPlayerFromCharacter(char) == nil
	local vel = char:GetAttribute("VelOriginal") or hum.WalkSpeed
	char:SetAttribute("VelOriginal", nil)
	if npc then hum.WalkSpeed = 0 end
	lista[char] = { npc = npc, vel = vel, ancorado = raiz.Anchored }
	raiz.AssemblyLinearVelocity = Vector3.zero
	raiz.Anchored = true
end

local function liberar(char, info)
	local raiz = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if raiz then
		raiz.Anchored = info.ancorado
		if info.npc and not raiz.Anchored and raiz:CanSetNetworkOwnership() then raiz:SetNetworkOwner(nil) end
	end
	local ff = char:FindFirstChild("AgarraoProtecao")
	if ff then ff:Destroy() end
	char:SetAttribute("Atordoado", nil)
	if info.npc and hum then hum.WalkSpeed = info.vel end
end

local function procurar(plr, char, raiz, dir)
	-- Hitbox unica do CombatCore (caixa frontal). O filtro antigo vira predicate.
	local box, size = CombatCore.frontBox(char, C.Alcance, 5.5, 6, 0.5)
	local alvos = CombatCore.queryBox(char, box, size, {
		maxVertical = 9,
		lineOfSight = true,
		maxTargets = 1,
		respectTeams = not C.AcertaAliados,
		direction = dir,
		minDot = 0,
		predicate = function(model, _humanoid, targetRoot)
			local targetPlayer = Players:GetPlayerFromCharacter(model)
			local ally = targetPlayer and not C.AcertaAliados and plr.Team and plr.Team == targetPlayer.Team
			local repeated = model:GetAttribute("Atordoado")
				and agora() - (model:GetAttribute("AgarradoEm") or 0) < 6
			local delta = (targetRoot.Position - raiz.Position) * Vector3.new(1, 0, 1)
			local aligned = delta.Magnitude > 0.1 and delta.Unit:Dot(dir) or 1
			local anchoredPlayer = targetPlayer ~= nil and targetRoot.Anchored
			return not ally and not repeated and not anchoredPlayer
				and not model:FindFirstChildOfClass("ForceField")
				and (aligned > 0.75 or delta.Magnitude < 3)
		end,
	})
	return alvos[1]
end

-- Lançamento usa o mesmo executor físico de todos os outros golpes.
local function arremessar(alvo, atacante, dir, nocaute)
	return CombatResolver.launch(alvo, atacante, dir, {
		forwardSpeed = C.ArremessoFrente,
		upSpeed = C.ArremessoCima,
		duration = 0.65,
		gravity = 80,
		wallBounce = 22,
		wallUp = 14,
		wallEvent = "Parede",
		landEvent = "Quique",
		hoverDuration = 0.2 + C.TempoSuspenso,
		hoverForward = C.QuiqueFrente,
		hoverY = -3,
		knockout = nocaute,
		remote = evento,
	})
end

local function contraAtacado(atacante, alvo)
	return CombatResolver.tryCounter(atacante, alvo)
end

local function executar(plr, char, dir, combo, lista)
	local hum, raiz = vivo(char)
	local function ok() return ativos[plr] == lista and vivo(char) ~= nil end
	local function esperar(seg)
		local t0 = os.clock()
		while os.clock() - t0 < seg do
			RunService.Heartbeat:Wait()
			if not ok() then return false end
		end
		return true
	end

	preparar(char, lista)
	CombatCore.beginAttack(char, "Starter")
	raiz.CFrame = CFrame.lookAt(raiz.Position, raiz.Position + dir)
	evento:FireAllClients("Aproximar", char, dir, combo)
	if not esperar(combo and C.PreparoExtender or C.PreparoStarter) then return end

	-- 1. APROXIMAÇÃO
	local alvo = procurar(plr, char, raiz, dir)
	local andou, chegou = 0, false
	while andou <= C.Alcance do
		if alvo and vivo(alvo) then
			local d = (alvo.HumanoidRootPart.Position - raiz.Position) * Vector3.new(1, 0, 1)
			if d.Magnitude <= C.Distancia + 0.8 then chegou = true; break end
			dir = d.Unit
		end
		local passo = C.VelocidadeAvanco * RunService.Heartbeat:Wait()
		if not ok() then return end
		andou += passo
		if workspace:Raycast(raiz.Position, dir * (passo + 1.5), filtro(char, alvo, workspace:FindFirstChild("VFX_Agarrao"))) then break end
		raiz.CFrame = CFrame.lookAt(raiz.Position + dir * passo, raiz.Position + dir * (passo + 1))
	end
	local vplr = alvo and Players:GetPlayerFromCharacter(alvo)
	if not chegou or not vivo(alvo) or alvo:FindFirstChildOfClass("ForceField") or (vplr and ativos[vplr]) then
		evento:FireAllClients("Errou", char)
		esperar(C.RecuperarErro)
		return true
	end

	-- O dummy defensor é estático: recebe o dano agregado, sem ser reposicionado.
	if CollectionService:HasTag(alvo, "PulsoDummy") then
		local escalaDummy = combo and C.EscalaExtender or C.EscalaStarter
		local danoTotal = (CombatDamage.get("Starter").damage or C.DanoArremesso)
		for _, golpe in S.golpes do danoTotal += (CombatDamage.get("StarterHit").damage or golpe.dano) end
		CombatResolver.applyHit(char, alvo, {
			damage = danoTotal * escalaDummy, kind = "Starter",
			knockback = 5, lift = 1, checkCounter = false,
		})
		liberar(char, lista[char])
		lista[char] = nil
		return true
	end

	-- 2. AGARRÃO
	if contraAtacado(char, alvo) then return end
	if CombatResolver.isBlockedByGuard(char, alvo) then
		CombatResolver.reportBlocked(char, alvo, "Starter")
		liberar(char, lista[char])
		lista[char] = nil
		return true
	end
	local vh, vr = vivo(alvo)
	preparar(alvo, lista)
	alvo:SetAttribute("AgarradoEm", agora())
	local params = filtro(char, alvo, workspace:FindFirstChild("VFX_Agarrao"))
	local posV = noChao(vh, vr, vr.Position, params)
	-- sem espaço atrás do atacante (parede): desloca o alvo, nunca sobrepõe os corpos
	if workspace:Raycast(posV, -dir * (C.Distancia + 1), params) then posV += dir * C.Distancia end
	local posA = noChao(hum, raiz, posV - dir * C.Distancia, params)
	local function colocar()
		vr.CFrame = CFrame.lookAt(posV, posV - dir)
		raiz.CFrame = CFrame.lookAt(posA, posA + dir)
	end
	colocar()
	evento:FireAllClients("Agarrar", char, alvo, dir)

	-- 3 e 4. SEQUÊNCIA COM INTENSIFICAÇÃO
	local escala = combo and C.EscalaExtender or C.EscalaStarter
	local t0 = os.clock()
	local function ate(t) return esperar(t - (os.clock() - t0)) and vivo(alvo) ~= nil end
	for _, g in S.golpes do
		if not ate(g.t) then return end
		CombatResolver.applyHit(char, alvo, { damage = (CombatDamage.get("StarterHit").damage or g.dano) * escala, kind = "Starter", step = g.t, nonlethal = true, ignoreForceField = true, ignoreBlock = true, checkCounter = false, applyKnockback = false, broadcast = false })
		if not workspace:Raycast(posV, dir * (g.avanco + 1.5), params) then
			posV += dir * g.avanco
			posA += dir * g.avanco
		end
		colocar()
	end

	-- 5. ARREMESSO
	if not ate(S.puxar) then return end
	evento:FireAllClients("Arremesso", char, alvo, dir)
	local inicio = posV
	local e0 = os.clock()
	while os.clock() - e0 < C.TempoErguer do
		RunService.Heartbeat:Wait()
		if not ok() or not vivo(alvo) then return end
		local k = math.clamp((os.clock() - e0 - 0.12) / (C.TempoErguer - 0.12), 0, 1)
		local p = inicio + Vector3.yAxis * (k * k * 3.6) + dir * (k * k * 1.4)
		vr.CFrame = CFrame.lookAt(p, p - dir)
	end
	local dano = (CombatDamage.get("Starter").damage or C.DanoArremesso) * escala
	local _, nocaute = CombatResolver.applyHit(char, alvo, {
		damage = dano, kind = "Starter", step = S.puxar, nonlethal = true, ignoreForceField = true,
		ignoreBlock = true, checkCounter = false, applyKnockback = false,
	})
	liberar(alvo, lista[alvo])
	lista[alvo] = nil
	arremessar(alvo, char, dir, nocaute)

	if not esperar(C.LivreApos) then return end
	liberar(char, lista[char])
	lista[char] = nil
	char:SetAttribute("UltimoAcertoEm", agora()) -- abre a continuação do combo
	return true
end

evento.OnServerEvent:Connect(function(plr, acao, dir)
	if acao ~= "Iniciar" or typeof(dir) ~= "Vector3" then return end
	dir *= Vector3.new(1, 0, 1)
	local char = plr.Character
	if not vivo(char) or ativos[plr] or char:GetAttribute("Atordoado") or char:GetAttribute("ExtensorAtivo")
		or char:GetAttribute("EnderAtivo") or (recargas[plr] or 0) > agora()
		or not (dir.Magnitude > 0.1 and dir.Magnitude < 1e4) then
		return evento:FireClient(plr, "Recusado")
	end
	local ultimo = char:GetAttribute("UltimoAcertoEm")
	local combo = ultimo ~= nil and agora() - ultimo <= C.JanelaCombo
	recargas[plr] = agora() + C.Recarga
	local lista = {}
	ativos[plr] = lista
	char:SetAttribute("AgarraoAtivo", true)

	task.spawn(function()
		local sucesso, concluiu = pcall(executar, plr, char, dir.Unit, combo, lista)
		if not sucesso then warn("[Agarrão] " .. tostring(concluiu)) end
		local interrompido = not (sucesso and concluiu)
		for c, info in lista do
			liberar(c, info)
			if interrompido then evento:FireAllClients("Cancelar", c) end
		end
		if ativos[plr] == lista then ativos[plr] = nil end
		char:SetAttribute("AgarraoAtivo", nil)
	end)
end)

Players.PlayerRemoving:Connect(function(plr)
	ativos[plr], recargas[plr] = nil, nil
end)

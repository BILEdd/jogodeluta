-- COMBO EXTENDER (arquivo único)
-- Insira este modelo em ServerScriptService e aperte Play. Não precisa mover mais nada.
-- F / Y / botão SOCO. Ajustes em GolpeExtensor > Config (dentro deste script).
-- Ligar ao combo (no servidor, quando outro golpe acertar):
--   atacante:SetAttribute("UltimoAcertoEm", workspace:GetServerTimeNow())
-- ServerScriptService > ExtensorServidor (Script)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CombatResolver = require(ServerScriptService:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("CombatResolver"))
local CombatCore = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Combat"):WaitForChild("CombatCore"))
local CombatDamage = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Combat"):WaitForChild("CombatDamage"))

local mod = ReplicatedStorage:WaitForChild("GolpeExtensor")
local C = require(mod.Config)

local evento = Instance.new("RemoteEvent")
evento.Name = "Evento"
evento.Parent = mod
mod.Parent = ReplicatedStorage -- instala o resto sozinho ao iniciar o jogo

local sessoes = {}   -- [player] = sessão ativa
local recargas = {}  -- [player] = instante liberado
local agora = function() return workspace:GetServerTimeNow() end

local function partes(char)
	local h = char and char:FindFirstChildOfClass("Humanoid")
	local r = char and char:FindFirstChild("HumanoidRootPart")
	if h and r and h.Health > 0 then return h, r end
	return nil
end

local function cancelar(plr)
	local s = sessoes[plr]
	if not s then return end
	sessoes[plr] = nil
	for _, c in s.conexoes do c:Disconnect() end
	s.char:SetAttribute("ExtensorAtivo", nil)
	evento:FireAllClients("Cancelar", s.char)
end

local function terminar(plr, s)
	if sessoes[plr] ~= s then return end
	sessoes[plr] = nil
	for _, c in s.conexoes do c:Disconnect() end
	s.char:SetAttribute("ExtensorAtivo", nil)
end

-- ===== Reação do alvo: o que faz o golpe ser um EXTENDER =====
local function lancar(alvo, atacante, dir, jaSuspenso)
	local hum, raiz = partes(alvo)
	if not hum then return 0 end
	local targetPlayer = Players:GetPlayerFromCharacter(alvo)
	if targetPlayer and sessoes[targetPlayer] then cancelar(targetPlayer) end

	return CombatResolver.launch(alvo, atacante, dir, {
		delay = C.HitStop,
		forwardSpeed = jaSuspenso and 6 or C.LancarFrente,
		upSpeed = jaSuspenso and 6 or C.LancarCima,
		duration = C.TempoSubida,
		gravity = 75,
		hoverDuration = C.TempoSuspenso,
		hoverForward = 0,
		hoverY = -2.5,
		wallBounce = C.QuiqueParede,
		wallUp = 18,
		wallEvent = "Quique",
		remote = evento,
		suspended = true,
		maxForce = 2000,
	})
end

local function inimigo(plr, alvo)
	local outro = Players:GetPlayerFromCharacter(alvo)
	if not outro or C.AcertaAliados then return true end
	return plr.Team == nil or plr.Team ~= outro.Team
end

-- integração com o Counter (não faz nada se ele não estiver instalado)
local function contraAtacado(atacante, alvo)
	return CombatResolver.tryCounter(atacante, alvo)
end

local function golpear(plr, s, dir)
	s.soltou = true
	local hum, raiz = partes(s.char)
	if not hum then return cancelar(plr) end
	CombatCore.beginAttack(s.char, "Extender")
	evento:FireAllClients("Soltar", s.char, dir)

	local origem, anterior = raiz.Position, raiz.Position
	local t0 = os.clock()
	while sessoes[plr] == s and os.clock() - t0 < C.TempoInvestida + C.ToleranciaRede do
		local atual = raiz.Position
		local comp = math.min((atual - anterior).Magnitude, C.DistanciaInvestida) + C.Alcance
		local centro = (anterior + atual) / 2 + dir * C.Alcance / 2
		anterior = atual

		local alvos = CombatResolver.queryBox(s.char,
			CFrame.lookAt(centro, centro + dir),
			Vector3.new(C.Largura, C.Altura, comp),
			{
				maxTargets = C.MaxAlvos,
				respectTeams = not C.AcertaAliados,
				excludeInstances = { workspace:FindFirstChild("VFX_Astral") },
				lineOfSight = true,
				predicate = function(model, _humanoid, targetRoot)
					if not inimigo(plr, model) then return false end
					local frente = (targetRoot.Position - origem):Dot(dir)
					return frente > -2 and frente < C.DistanciaInvestida + C.Alcance + 3
				end,
			})

		if #alvos > 0 then
			for _, alvo in alvos do
				if contraAtacado(s.char, alvo) then return cancelar(plr) end
			end
			local lista = {}
			for _, alvo in alvos do
				local h, r = partes(alvo)
				local repetido = alvo:GetAttribute("ExtSuspenso") == true
				local dmgInfo = CombatDamage.get(repetido and "ExtenderRepeat" or "Extender")
				local applied, _, blocked = CombatResolver.applyHit(s.char, alvo, {
					damage = dmgInfo.damage or (repetido and C.DanoRepetido or C.Dano),
					kind = "Extender",
					step = 1,
					stun = 0.25,
					applyKnockback = false,
					checkCounter = false,
				})
				if applied and not blocked then
					local dur = lancar(alvo, s.char, dir, repetido)
					table.insert(lista, { alvo = alvo, pos = r.Position, dur = dur or 0 })
				end
			end
			s.char:SetAttribute("UltimoAcertoEm", agora())
			evento:FireAllClients("Impacto", s.char, dir, lista)
			task.delay(C.HitStop + C.CancelarApos, terminar, plr, s)
			return
		end
		RunService.Heartbeat:Wait()
	end
	if sessoes[plr] == s then
		evento:FireAllClients("Errou", s.char)
		task.delay(C.RecuperarErro, terminar, plr, s)
	end
end

local function iniciar(plr)
	local char = plr.Character
	local hum, raiz = partes(char)
	if not hum or sessoes[plr] or char:GetAttribute("Atordoado") or (char:GetAttribute("StunUntil") or 0) > workspace:GetServerTimeNow()
		or (recargas[plr] or 0) > agora()
		or char:GetAttribute("FightStyle") ~= "PulsoAstral" then
		return evento:FireClient(plr, "Recusado")
	end
	local ultimo = char:GetAttribute("UltimoAcertoEm")
	local rapido = C.ForcarModoCombo or (ultimo ~= nil and agora() - ultimo <= C.JanelaCombo)
	local s = { char = char, inicio = agora(), rapido = rapido, soltou = false, conexoes = {} }
	sessoes[plr] = s
	recargas[plr] = agora() + C.Recarga
	char:SetAttribute("ExtensorAtivo", true)

	local vida = hum.Health
	table.insert(s.conexoes, hum.HealthChanged:Connect(function(v)
		if v <= 0 or (C.InterrompeComDano and v < vida and not s.soltou) then cancelar(plr) end
		vida = v
	end))
	table.insert(s.conexoes, char.AncestryChanged:Connect(function()
		if not char:IsDescendantOf(workspace) then cancelar(plr) end
	end))

	for _, outro in Players:GetPlayers() do
		if outro ~= plr then evento:FireClient(outro, "Inicio", char, rapido) end
	end

	local total = (rapido and C.PreparoCombo + C.CargaCombo or C.Preparo + C.Carga)
	task.delay(total + C.SegurarMaximo + C.ToleranciaRede, function()
		if sessoes[plr] == s and not s.soltou then
			local v = raiz.CFrame.LookVector * Vector3.new(1, 0, 1)
			golpear(plr, s, v.Magnitude > 0.1 and v.Unit or Vector3.zAxis)
		end
	end)
end

evento.OnServerEvent:Connect(function(plr, acao, dir)
	if acao == "Iniciar" then
		iniciar(plr)
	elseif acao == "Soltar" then
		local s = sessoes[plr]
		if not s or s.soltou or typeof(dir) ~= "Vector3" then return end
		dir *= Vector3.new(1, 0, 1)
		if not (dir.Magnitude > 0.1 and dir.Magnitude < 1e4) then return end
		-- nunca antes de atingir o potencial máximo
		local total = (s.rapido and C.PreparoCombo + C.CargaCombo or C.Preparo + C.Carga) + C.MinimoNoMaximo
		if agora() - s.inicio < total - C.ToleranciaRede then return end
		golpear(plr, s, dir.Unit)
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	cancelar(plr)
	recargas[plr] = nil
end)

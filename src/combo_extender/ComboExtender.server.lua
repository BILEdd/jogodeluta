-- COMBO EXTENDER (arquivo único)
-- Insira este modelo em ServerScriptService e aperte Play. Não precisa mover mais nada.
-- F / Y / botão SOCO. Ajustes em GolpeExtensor > Config (dentro deste script).
-- Ligar ao combo (no servidor, quando outro golpe acertar):
--   atacante:SetAttribute("UltimoAcertoEm", workspace:GetServerTimeNow())
-- ServerScriptService > ExtensorServidor (Script)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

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
	if not hum then return end
	if sessoes[Players:GetPlayerFromCharacter(alvo)] then
		cancelar(Players:GetPlayerFromCharacter(alvo))
	end

	local seq = (alvo:GetAttribute("ExtensorSeq") or 0) + 1
	alvo:SetAttribute("ExtensorSeq", seq)
	local duracao = jaSuspenso and 0.35 or (C.HitStop + C.TempoSubida + C.TempoSuspenso)
	alvo:SetAttribute("Atordoado", true)
	alvo:SetAttribute("ExtSuspenso", true)
	alvo:SetAttribute("AtordoadoAte", agora() + duracao)

	local ehNPC = Players:GetPlayerFromCharacter(alvo) == nil
	if ehNPC then
		if alvo:GetAttribute("VelOriginal") == nil then
			alvo:SetAttribute("VelOriginal", hum.WalkSpeed)
		end
		hum.WalkSpeed = 0
		if raiz:CanSetNetworkOwnership() then raiz:SetNetworkOwner(nil) end
	end

	for _, n in { "ExtVel", "ExtAtt" } do
		local antigo = raiz:FindFirstChild(n)
		if antigo then antigo:Destroy() end
	end
	local att = Instance.new("Attachment")
	att.Name, att.Parent = "ExtAtt", raiz
	local lv = Instance.new("LinearVelocity")
	lv.Name = "ExtVel"
	lv.Attachment0 = att
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.MaxForce = raiz.AssemblyMass * 2000
	lv.VectorVelocity = Vector3.zero -- hit-stop
	lv.Parent = raiz

	local function vivo() return alvo:GetAttribute("ExtensorSeq") == seq and lv.Parent ~= nil end

	task.spawn(function()
		task.wait(C.HitStop)
		if not vivo() then return end
		local vel = dir * (jaSuspenso and 6 or C.LancarFrente) + Vector3.yAxis * (jaSuspenso and 6 or C.LancarCima)
		local t0, quicou = os.clock(), false
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { alvo, atacante, workspace:FindFirstChild("VFX_Extensor") }
		while vivo() and os.clock() - t0 < duracao - C.HitStop do
			local t = os.clock() - t0
			if not quicou and vel.Magnitude > 4 then
				local h = Vector3.new(vel.X, 0, vel.Z)
				local hit = h.Magnitude > 1 and workspace:Raycast(raiz.Position, h.Unit * 4, params)
				if hit and hit.Instance.CanCollide and math.abs(hit.Normal.Y) < 0.5 then
					quicou = true -- quique na parede: devolve o alvo para o atacante
					vel = hit.Normal * C.QuiqueParede + Vector3.yAxis * 18
					evento:FireAllClients("Quique", hit.Position, hit.Normal)
				end
			end
			if t < C.TempoSubida then
				lv.VectorVelocity = vel
			else
				lv.VectorVelocity = Vector3.new(vel.X * 0.08, -2.5, vel.Z * 0.08) -- flutua: janela de combo
			end
			RunService.Heartbeat:Wait()
		end
		if alvo:GetAttribute("ExtensorSeq") ~= seq then return end
		lv:Destroy()
		att:Destroy()
		alvo:SetAttribute("Atordoado", nil)
		alvo:SetAttribute("ExtSuspenso", nil)
		if ehNPC then
			hum.WalkSpeed = alvo:GetAttribute("VelOriginal") or 16
			alvo:SetAttribute("VelOriginal", nil)
		end
	end)
	return duracao
end

local function inimigo(plr, alvo)
	local outro = Players:GetPlayerFromCharacter(alvo)
	if not outro or C.AcertaAliados then return true end
	return plr.Team == nil or plr.Team ~= outro.Team
end

-- integração com o Counter (não faz nada se ele não estiver instalado)
local function contraAtacado(atacante, alvo)
	local f = game:GetService("ServerStorage"):FindFirstChild("TentarContraAtaque")
	return f ~= nil and f:Invoke(atacante, alvo) == true
end

local function golpear(plr, s, dir)
	s.soltou = true
	local hum, raiz = partes(s.char)
	if not hum then return cancelar(plr) end
	evento:FireAllClients("Soltar", s.char, dir)

	local origem, anterior = raiz.Position, raiz.Position
	local t0 = os.clock()
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { s.char }

	while sessoes[plr] == s and os.clock() - t0 < C.TempoInvestida + C.ToleranciaRede do
		local atual = raiz.Position
		local comp = math.min((atual - anterior).Magnitude, C.DistanciaInvestida) + C.Alcance
		local centro = (anterior + atual) / 2 + dir * C.Alcance / 2
		local caixa = workspace:GetPartBoundsInBox(CFrame.lookAt(centro, centro + dir),
			Vector3.new(C.Largura, C.Altura, comp), params)
		anterior = atual

		local alvos, vistos = {}, {}
		for _, p in caixa do
			local modelo = p:FindFirstAncestorOfClass("Model")
			while modelo and not modelo:FindFirstChildOfClass("Humanoid") do
				modelo = modelo:FindFirstAncestorOfClass("Model")
			end
			if modelo and not vistos[modelo] and #alvos < C.MaxAlvos then
				vistos[modelo] = true
				local h, r = partes(modelo)
				if h and inimigo(plr, modelo) and not modelo:FindFirstChildOfClass("ForceField") then
					local frente = (r.Position - origem):Dot(dir)
					if frente > -2 and frente < C.DistanciaInvestida + C.Alcance + 3 then
						-- sem acertar através de parede
						local rp = RaycastParams.new()
						rp.FilterType = Enum.RaycastFilterType.Exclude
						rp.FilterDescendantsInstances = { s.char, modelo, workspace:FindFirstChild("VFX_Extensor") }
						local bloqueio = workspace:Raycast(origem, r.Position - origem, rp)
						if not (bloqueio and bloqueio.Instance.CanCollide) then
							table.insert(alvos, modelo)
						end
					end
				end
			end
		end

		if #alvos > 0 then
			for _, alvo in alvos do
				if contraAtacado(s.char, alvo) then return cancelar(plr) end
			end
			local lista = {}
			for _, alvo in alvos do
				local h, r = partes(alvo)
				local repetido = alvo:GetAttribute("ExtSuspenso") == true
				h:TakeDamage(repetido and C.DanoRepetido or C.Dano)
				local dur = lancar(alvo, s.char, dir, repetido)
				table.insert(lista, { alvo = alvo, pos = r.Position, dur = dur or 0 })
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
	if not hum or sessoes[plr] or char:GetAttribute("Atordoado") or (recargas[plr] or 0) > agora() then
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

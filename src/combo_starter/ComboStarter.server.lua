-- COMBO STARTER / EXTENDER: agarrão (arquivo único)
-- Insira este modelo em ServerScriptService e aperte Play.
-- H / R1 (controle) / botão AGARRAR. Ajustes em GolpeAgarrao > Config e Sequencia.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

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
	local melhor, nota
	local vistos = {}
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = { char }
	for _, p in workspace:GetPartBoundsInRadius(raiz.Position, C.Alcance + 3, op) do
		local m = p:FindFirstAncestorOfClass("Model")
		while m and not m:FindFirstChildOfClass("Humanoid") do m = m:FindFirstAncestorOfClass("Model") end
		if m and not vistos[m] then
			vistos[m] = true
			local h, r = vivo(m)
			local outro = Players:GetPlayerFromCharacter(m)
			local aliado = outro and not C.AcertaAliados and plr.Team and plr.Team == outro.Team
			-- um alvo não pode ser agarrado duas vezes no mesmo combo
			local repetido = m:GetAttribute("Atordoado") and agora() - (m:GetAttribute("AgarradoEm") or 0) < 6
			if h and not aliado and not repetido and not m:FindFirstChildOfClass("ForceField") and not r.Anchored then
				local d = (r.Position - raiz.Position) * Vector3.new(1, 0, 1)
				local alinhado = d.Magnitude > 0.1 and d.Unit:Dot(dir) or 1
				if (alinhado > 0.75 or d.Magnitude < 3) and math.abs(r.Position.Y - raiz.Position.Y) < 9
					and not workspace:Raycast(raiz.Position, r.Position - raiz.Position, filtro(char, m)) then
					local n = d.Magnitude * (2 - alinhado)
					if not nota or n < nota then melhor, nota = m, n end
				end
			end
		end
	end
	return melhor
end

-- Arremesso físico. Usa o mesmo protocolo do Extender (ExtensorSeq / ExtVel),
-- então qualquer golpe seguinte assume o controle do alvo sem conflito.
local function arremessar(alvo, atacante, dir, nocaute)
	local hum, raiz = vivo(alvo)
	if not hum then return end
	local seq = (alvo:GetAttribute("ExtensorSeq") or 0) + 1
	alvo:SetAttribute("ExtensorSeq", seq)
	alvo:SetAttribute("AgarraoSeq", seq)
	alvo:SetAttribute("Atordoado", true)
	local npc = Players:GetPlayerFromCharacter(alvo) == nil
	if npc then
		alvo:SetAttribute("VelOriginal", hum.WalkSpeed)
		hum.WalkSpeed = 0
	end
	local alt = hum.RigType == Enum.HumanoidRigType.R6 and 3 or hum.HipHeight + raiz.Size.Y / 2
	local att = Instance.new("Attachment")
	att.Name, att.Parent = "ExtAtt", raiz
	local lv = Instance.new("LinearVelocity")
	lv.Name, lv.Attachment0 = "ExtVel", att
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.MaxForce = raiz.AssemblyMass * 3000
	lv.VectorVelocity = dir * C.ArremessoFrente + Vector3.yAxis * C.ArremessoCima
	lv.Parent = raiz

	local function meu() return alvo:GetAttribute("ExtensorSeq") == seq and lv.Parent ~= nil end
	local params = filtro(alvo, atacante, workspace:FindFirstChild("VFX_Agarrao"))

	task.spawn(function()
		local vel = lv.VectorVelocity
		local t0 = os.clock()
		local bateu = false
		local function parede()
			if bateu then return end
			local h = Vector3.new(vel.X, 0, vel.Z)
			local hit = h.Magnitude > 4 and workspace:Raycast(raiz.Position, h.Unit * 3.5, params)
			if hit and math.abs(hit.Normal.Y) < 0.5 then
				bateu = true
				vel = hit.Normal * 22 + Vector3.yAxis * math.max(vel.Y, 10)
				evento:FireAllClients("Parede", hit.Position, hit.Normal)
			end
		end
		while meu() and os.clock() - t0 < 0.65 do -- arco até o chão
			local dt = RunService.Heartbeat:Wait()
			vel -= Vector3.new(0, 80 * dt, 0)
			parede()
			lv.VectorVelocity = vel
			if vel.Y < 0 and workspace:Raycast(raiz.Position, Vector3.new(0, -alt - 0.8, 0), params) then break end
		end
		if meu() then
			evento:FireAllClients("Quique", alvo)
			local frente = bateu and Vector3.new(vel.X, 0, vel.Z).Unit * C.QuiqueFrente or dir * C.QuiqueFrente
			local t1 = os.clock()
			while meu() and os.clock() - t1 < 0.2 + C.TempoSuspenso do
				lv.VectorVelocity = os.clock() - t1 < 0.2 and frente + Vector3.yAxis * C.QuiqueCima
					or frente * 0.25 + Vector3.new(0, -3, 0)
				RunService.Heartbeat:Wait()
			end
		end
		if alvo:GetAttribute("ExtensorSeq") ~= seq then return end -- outro golpe assumiu
		lv:Destroy()
		att:Destroy()
		alvo:SetAttribute("Atordoado", nil)
		if npc then
			hum.WalkSpeed = alvo:GetAttribute("VelOriginal") or 16
			alvo:SetAttribute("VelOriginal", nil)
		end
		if nocaute then hum.Health = 0 end
	end)
end

-- integração com o Counter (não faz nada se ele não estiver instalado)
local function contraAtacado(atacante, alvo)
	local f = game:GetService("ServerStorage"):FindFirstChild("TentarContraAtaque")
	return f ~= nil and f:Invoke(atacante, alvo) == true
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

	-- 2. AGARRÃO
	if contraAtacado(char, alvo) then return end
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
		vh.Health = math.max(vh.Health - g.dano * escala, 1)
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
	local dano = C.DanoArremesso * escala
	local nocaute = vh.Health - dano <= 0
	vh.Health = nocaute and 1 or vh.Health - dano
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

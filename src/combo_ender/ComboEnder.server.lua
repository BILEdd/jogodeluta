-- COMBO ENDER (arquivo único)
-- Insira este modelo em ServerScriptService e aperte Play.
-- G / X (controle) / botão ENDER. Ajustes em GolpeEnder > Config e Sequencia.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local mod = ReplicatedStorage:WaitForChild("GolpeEnder")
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
	ff.Name, ff.Visible, ff.Parent = "EnderProtecao", false, char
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
	local ff = char:FindFirstChild("EnderProtecao")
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
	for _, p in workspace:GetPartBoundsInRadius(raiz.Position, C.DistanciaInvestida, op) do
		local m = p:FindFirstAncestorOfClass("Model")
		while m and not m:FindFirstChildOfClass("Humanoid") do m = m:FindFirstAncestorOfClass("Model") end
		if m and not vistos[m] then
			vistos[m] = true
			local h, r = vivo(m)
			local outro = Players:GetPlayerFromCharacter(m)
			local aliado = outro and not C.AcertaAliados and plr.Team and plr.Team == outro.Team
			local ff = m:FindFirstChildOfClass("ForceField")
			if h and not aliado and not ff and not r.Anchored then
				local d = (r.Position - raiz.Position) * Vector3.new(1, 0, 1)
				local alinhado = d.Magnitude > 0.1 and d.Unit:Dot(dir) or 1
				if alinhado > 0.8 and math.abs(r.Position.Y - raiz.Position.Y) < 9
					and not workspace:Raycast(raiz.Position, r.Position - raiz.Position, filtro(char, m)) then
					local n = d.Magnitude * (2 - alinhado)
					if not nota or n < nota then melhor, nota = m, n end
				end
			end
		end
	end
	return melhor
end

-- integração com o Counter (não faz nada se ele não estiver instalado)
local function contraAtacado(atacante, alvo)
	local f = game:GetService("ServerStorage"):FindFirstChild("TentarContraAtaque")
	return f ~= nil and f:Invoke(atacante, alvo) == true
end

local function executar(plr, char, dir, rapido, lista)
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
	evento:FireAllClients("Ativar", char, rapido)
	if not esperar(rapido and C.AtivacaoCombo or C.Ativacao) then return end

	-- APROXIMAÇÃO
	local alvo = procurar(plr, char, raiz, dir)
	evento:FireAllClients("Correr", char, dir)
	local percorrido = 0
	while true do
		if alvo and vivo(alvo) then
			local d = (alvo.HumanoidRootPart.Position - raiz.Position) * Vector3.new(1, 0, 1)
			if d.Magnitude <= C.Distancia + 1 then break end
			dir = d.Unit
		end
		local passo = C.VelocidadeInvestida * RunService.Heartbeat:Wait()
		if not ok() then return end
		percorrido += passo
		if percorrido > C.DistanciaInvestida or workspace:Raycast(raiz.Position, dir * (passo + 2), filtro(char, alvo, workspace:FindFirstChild("VFX_Ender"))) then
			alvo = nil
			break
		end
		raiz.CFrame = CFrame.lookAt(raiz.Position + dir * passo, raiz.Position + dir * (passo + 1))
	end
	if not alvo or not vivo(alvo) or alvo:FindFirstChildOfClass("ForceField") then
		evento:FireAllClients("Errou", char)
		esperar(C.RecuperarErro)
		return true
	end

	-- SEQUÊNCIA
	if contraAtacado(char, alvo) then return end
	local vh, vr = vivo(alvo)
	local vplr = Players:GetPlayerFromCharacter(alvo)
	if vplr and ativos[vplr] then return end
	preparar(alvo, lista)
	local params = filtro(char, alvo, workspace:FindFirstChild("VFX_Ender"))
	local posV = noChao(vh, vr, vr.Position, params)
	local posA = noChao(hum, raiz, posV - dir * C.Distancia, params)
	local function colocar()
		vr.CFrame = CFrame.lookAt(posV, posV - dir)
		raiz.CFrame = CFrame.lookAt(posA, posA + dir)
	end
	colocar()
	evento:FireAllClients("Sequencia", char, alvo, dir)

	local t0 = os.clock()
	local function ate(t) return esperar(t - (os.clock() - t0)) and vivo(alvo) ~= nil end
	for _, g in S.golpes do
		if not ate(g.t) then return end
		vh.Health = math.max(vh.Health - g.dano * C.EscalaDano, 1) -- o nocaute fica para o golpe final
		local avanco = g.avanco
		if workspace:Raycast(posV, dir * (avanco + 1.5), params) then avanco = 0 end
		posV += dir * avanco
		posA += dir * avanco
		colocar()
	end
	if not ate(S.final) then return end

	-- GOLPE FINAL
	evento:FireAllClients("Final", char, alvo, dir)
	task.wait(0.16) -- hit-stop
	if not vivo(alvo) then return end
	-- se for nocaute, a morte só acontece depois do voo
	local nocaute = vh.Health - C.DanoFinal * C.EscalaDano <= 0
	vh.Health = nocaute and 1 or vh.Health - C.DanoFinal * C.EscalaDano
	char:SetAttribute("UltimoAcertoEm", nil) -- ender encerra o combo

	-- voo com arco, parando em paredes e no chão (vítima continua ancorada)
	local vel = dir * C.LancarFrente + Vector3.new(0, C.LancarCima, 0)
	local base = posV.Y
	local voo = os.clock()
	while os.clock() - voo < C.TempoVoo do
		local dt = RunService.Heartbeat:Wait()
		if ativos[plr] ~= lista or not alvo.Parent then return end
		vel = Vector3.new(vel.X * math.exp(-2.5 * dt), vel.Y - 95 * dt, vel.Z * math.exp(-2.5 * dt))
		local passo = vel * dt
		local h = Vector3.new(passo.X, 0, passo.Z)
		if h.Magnitude > 0.01 then
			local hit = workspace:Raycast(posV, h + h.Unit * 2, params)
			if hit then
				evento:FireAllClients("Parede", hit.Position, hit.Normal)
				vel = Vector3.new(0, math.min(vel.Y, 0), 0)
				passo = Vector3.new(0, passo.Y, 0)
			end
		end
		posV += passo
		if posV.Y < base then posV = Vector3.new(posV.X, base, posV.Z) end
		vr.CFrame = CFrame.lookAt(posV, posV - dir)
	end
	local queda = noChao(vh, vr, posV, params)
	vr.CFrame = CFrame.lookAt(queda, queda - dir)
	if nocaute then vh.Health = 0 end

	-- o atacante fica livre; o alvo segue caído e protegido
	liberar(char, lista[char])
	lista[char] = nil
	char:SetAttribute("EnderAtivo", nil)
	return esperar(C.TempoCaido + C.TempoLevantar)
end

evento.OnServerEvent:Connect(function(plr, acao, dir)
	if acao ~= "Iniciar" or typeof(dir) ~= "Vector3" then return end
	dir *= Vector3.new(1, 0, 1)
	local char = plr.Character
	local ultimo = char and char:GetAttribute("UltimoAcertoEm")
	local rapido = ultimo ~= nil and agora() - ultimo <= C.JanelaCombo
	if not vivo(char) or ativos[plr] or char:GetAttribute("Atordoado") or char:GetAttribute("ExtensorAtivo")
		or (recargas[plr] or 0) > agora() or (C.ExigeCombo and not rapido)
		or not (dir.Magnitude > 0.1 and dir.Magnitude < 1e4) then
		return evento:FireClient(plr, "Recusado")
	end
	recargas[plr] = agora() + C.Recarga
	local lista = {}
	ativos[plr] = lista
	char:SetAttribute("EnderAtivo", true)

	task.spawn(function()
		local sucesso, concluiu = pcall(executar, plr, char, dir.Unit, rapido, lista)
		if not sucesso then warn("[Ender] " .. tostring(concluiu)) end
		-- limpeza garantida: ninguém fica ancorado
		local interrompido = not (sucesso and concluiu) and next(lista) ~= nil
		for c, info in lista do
			liberar(c, info)
			if interrompido then evento:FireAllClients("Cancelar", c) end
		end
		if ativos[plr] == lista then ativos[plr] = nil end
		char:SetAttribute("EnderAtivo", nil)
	end)
end)

Players.PlayerRemoving:Connect(function(plr)
	ativos[plr], recargas[plr] = nil, nil
end)

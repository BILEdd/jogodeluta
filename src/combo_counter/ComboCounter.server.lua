-- COUNTER / REVERSAL (arquivo único)
-- Insira em ServerScriptService. R / L1 / botão COUNTER.
-- Seus outros golpes, no servidor, ANTES de causar dano:
--   local f = game:GetService("ServerStorage"):FindFirstChild("TentarContraAtaque")
--   if f and f:Invoke(personagemAtacante, personagemAlvo) then return end
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local mod = ReplicatedStorage:WaitForChild("GolpeCounter")
local C = require(mod.Config)
local T = require(mod.Tempos)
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
	ff.Name, ff.Visible, ff.Parent = "ContraProtecao", false, char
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
	local ff = char:FindFirstChild("ContraProtecao")
	if ff then ff:Destroy() end
	char:SetAttribute("Atordoado", nil)
	if info.npc and hum then hum.WalkSpeed = info.vel end
end

local posturas = {} -- [player] = { char, ate, reversal }

local function liberarTudo(lista)
	for c, info in lista do liberar(c, info) end
	table.clear(lista)
end

local function arremessar(alvo, defensor, dir, nocaute)
	local hum, raiz = vivo(alvo)
	if not hum then return end
	local seq = (alvo:GetAttribute("ExtensorSeq") or 0) + 1
	alvo:SetAttribute("ExtensorSeq", seq)
	alvo:SetAttribute("ContraSeq", seq)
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
	lv.RelativeTo, lv.MaxForce = Enum.ActuatorRelativeTo.World, raiz.AssemblyMass * 3000
	lv.VectorVelocity = dir * C.LancarFrente + Vector3.yAxis * C.LancarCima
	lv.Parent = raiz
	local function meu() return alvo:GetAttribute("ExtensorSeq") == seq and lv.Parent ~= nil end
	local params = filtro(alvo, defensor, workspace:FindFirstChild("VFX_Contra"))

	task.spawn(function()
		local vel, t0 = lv.VectorVelocity, os.clock()
		while meu() and os.clock() - t0 < 0.7 do
			local dt = RunService.Heartbeat:Wait()
			vel -= Vector3.new(0, 75 * dt, 0)
			local h = Vector3.new(vel.X, 0, vel.Z)
			local hit = h.Magnitude > 4 and workspace:Raycast(raiz.Position, h.Unit * 3.5, params)
			if hit and math.abs(hit.Normal.Y) < 0.5 then
				vel = Vector3.new(0, vel.Y, 0)
				evento:FireAllClients("Parede", hit.Position, hit.Normal)
			end
			lv.VectorVelocity = vel
			if vel.Y < 0 and workspace:Raycast(raiz.Position, Vector3.new(0, -alt - 0.8, 0), params) then break end
		end
		if meu() then
			evento:FireAllClients("Queda", alvo)
			local t1 = os.clock()
			while meu() and os.clock() - t1 < 0.9 do -- derrapa e fica caído
				local k = math.max(1 - (os.clock() - t1) / 0.35, 0)
				lv.VectorVelocity = dir * 16 * k + Vector3.new(0, -12, 0)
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

local function contraAtacar(plr, def, atk, especial, lista)
	local dh, dr = vivo(def)
	local ah, ar = vivo(atk)
	if not dh or not ah then return end
	local dir = (ar.Position - dr.Position) * Vector3.new(1, 0, 1)
	dir = dir.Magnitude > 0.1 and dir.Unit or dr.CFrame.LookVector
	preparar(def, lista)
	preparar(atk, lista)
	local params = filtro(def, atk, workspace:FindFirstChild("VFX_Contra"))
	local posD = noChao(dh, dr, dr.Position, params)
	if workspace:Raycast(posD, dir * (T.distancia + 1), params) then posD -= dir * T.distancia end
	local posA = noChao(ah, ar, posD + dir * T.distancia, params)
	dr.CFrame = CFrame.lookAt(posD, posD + dir)
	ar.CFrame = CFrame.lookAt(posA, posA - dir)
	evento:FireAllClients("Disparar", def, atk, dir)

	local function esperar(s)
		local t0 = os.clock()
		while os.clock() - t0 < s do
			RunService.Heartbeat:Wait()
			if ativos[plr] ~= lista or not vivo(def) or not atk.Parent then return false end
		end
		return true
	end

	if not esperar(T.impacto) or not vivo(atk) then return end
	local dano = C.Dano * (especial and C.BonusGolpeEspecial or 1)
	local nocaute = ah.Health - dano <= 0
	ah.Health = nocaute and 1 or ah.Health - dano
	if not esperar(T.hitstop) then return end
	liberar(atk, lista[atk])
	lista[atk] = nil
	arremessar(atk, def, dir, nocaute)
	if not esperar(T.livre - T.impacto - T.hitstop) then return end
	liberarTudo(lista)
	def:SetAttribute("UltimoAcertoEm", agora()) -- você recupera a iniciativa
	return true
end

-- chamada pelos golpes ANTES de aplicarem o acerto. true = o ataque foi contra-atacado
local function tentar(atacante, alvo)
	local plr = alvo and Players:GetPlayerFromCharacter(alvo)
	local p = plr and posturas[plr]
	if not p or p.char ~= alvo or agora() > p.ate or ativos[plr] then return false end
	local _, ar = vivo(atacante)
	local _, dr = vivo(alvo)
	if not ar or not dr or atacante == alvo or (ar.Position - dr.Position).Magnitude > C.AlcanceMaximo then return false end
	local outro = Players:GetPlayerFromCharacter(atacante)
	if outro and not C.AcertaAliados and plr.Team and plr.Team == outro.Team then return false end

	posturas[plr] = nil
	local especial = atacante:GetAttribute("ExtensorAtivo") or atacante:GetAttribute("AgarraoAtivo")
		or atacante:GetAttribute("EnderAtivo")
	local lista = {}
	ativos[plr] = lista
	recargas[plr] = agora() + (p.reversal and C.RecargaReversal or C.RecargaAcerto)
	alvo:SetAttribute("ContraAtivo", true)

	task.defer(function() -- deixa o golpe do atacante se encerrar primeiro
		local ok, concluiu = pcall(contraAtacar, plr, alvo, atacante, especial, lista)
		if not ok then warn("[Counter] " .. tostring(concluiu)) end
		if not (ok and concluiu) then
			for c, info in lista do
				liberar(c, info)
				evento:FireAllClients("Cancelar", c)
			end
		end
		if ativos[plr] == lista then ativos[plr] = nil end
		alvo:SetAttribute("ContraAtivo", nil)
	end)
	return true
end

local funcao = Instance.new("BindableFunction")
funcao.Name = "TentarContraAtaque"
funcao.OnInvoke = tentar
funcao.Parent = game:GetService("ServerStorage")

evento.OnServerEvent:Connect(function(plr, acao)
	if acao ~= "Postura" then return end
	local char = plr.Character
	local hum, raiz = vivo(char)
	if not hum or ativos[plr] or posturas[plr] or (recargas[plr] or 0) > agora() or raiz.Anchored
		or char:FindFirstChild("AgarraoProtecao") or char:FindFirstChild("EnderProtecao")
		or char:GetAttribute("ExtensorAtivo") or char:GetAttribute("AgarraoAtivo") or char:GetAttribute("EnderAtivo") then
		return evento:FireClient(plr, "Recusado")
	end
	local reversal = char:GetAttribute("Atordoado") == true
	local janela = reversal and C.JanelaReversal or C.Janela
	local p = { char = char, ate = agora() + janela, reversal = reversal }
	posturas[plr] = p
	evento:FireAllClients("Postura", char, janela, reversal)

	task.delay(janela + 0.02, function()
		if posturas[plr] ~= p then return end
		posturas[plr] = nil
		recargas[plr] = agora() + (reversal and C.RecargaReversal or C.RecargaErro)
		evento:FireAllClients("Falhou", char)
	end)

	-- treino (só no Studio): o boneco mais próximo ataca você
	if C.ModoTreino and RunService:IsStudio() then
		task.delay(0.12, function()
			if posturas[plr] ~= p then return end
			for _, h in workspace:GetDescendants() do
				if h:IsA("Humanoid") and h.Parent ~= char and not Players:GetPlayerFromCharacter(h.Parent) then
					local r = h.Parent:FindFirstChild("HumanoidRootPart")
					if r and not r.Anchored and (r.Position - raiz.Position).Magnitude <= 9 and tentar(h.Parent, char) then return end
				end
			end
		end)
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	ativos[plr], recargas[plr], posturas[plr] = nil, nil, nil
end)

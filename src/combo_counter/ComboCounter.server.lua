-- COUNTER / REVERSAL (arquivo único)
-- Insira em ServerScriptService. R / L1 / botão COUNTER.
-- Seus outros golpes, no servidor, ANTES de causar dano:
--   local f = game:GetService("ServerStorage"):FindFirstChild("TentarContraAtaque")
--   if f and f:Invoke(personagemAtacante, personagemAlvo) then return end
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CombatResolver = require(ServerScriptService:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("CombatResolver"))
local CombatCore = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Combat"):WaitForChild("CombatCore"))
local CombatDamage = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Combat"):WaitForChild("CombatDamage"))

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
	return CombatResolver.launch(alvo, defensor, dir, {
		forwardSpeed = C.LancarFrente,
		upSpeed = C.LancarCima,
		duration = 0.7,
		gravity = 75,
		wallBounce = 22,
		wallUp = 14,
		wallEvent = "Parede",
		landEvent = "Queda",
		hoverDuration = 0.9,
		hoverForward = 16,
		hoverY = -12,
		knockout = nocaute,
		remote = evento,
	})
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
	CombatCore.beginAttack(def, "Counter")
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
	local dano = (CombatDamage.get("Counter").damage or C.Dano) * (especial and C.BonusGolpeEspecial or 1)
	local _, nocaute = CombatResolver.applyHit(def, atk, {
		damage = dano, kind = "Counter", nonlethal = true, ignoreForceField = true,
		ignoreBlock = true, checkCounter = false, applyKnockback = false,
	})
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
		or char:GetAttribute("ExtensorAtivo") or char:GetAttribute("AgarraoAtivo") or char:GetAttribute("EnderAtivo")
		or char:GetAttribute("FightStyle") ~= "PulsoAstral" then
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
					local alvoDummy = h.Parent
					local r = alvoDummy and alvoDummy:FindFirstChild("HumanoidRootPart")
					if r and alvoDummy:IsA("Model") and (r.Position - raiz.Position).Magnitude <= 9 and tentar(alvoDummy, char) then return end
				end
			end
		end)
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	ativos[plr], recargas[plr], posturas[plr] = nil, nil, nil
end)

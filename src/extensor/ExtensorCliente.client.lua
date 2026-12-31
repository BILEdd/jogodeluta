-- StarterPlayer > StarterPlayerScripts > ExtensorCliente (LocalScript)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local mod = ReplicatedStorage:WaitForChild("GolpeExtensor")
local C = require(mod:WaitForChild("Config"))
local P = require(mod:WaitForChild("Poses"))
local E = require(mod:WaitForChild("Efeitos"))
local evento = mod:WaitForChild("Evento")
local eu = Players.LocalPlayer

local anims = {}   -- [personagem] = estado de animação
local recargaAte = 0
local segurando = false
local tremor, fovSoco = 0, 0
local fovBase = nil

-- ===== Interface: barra de carga =====
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.Parent = "ExtensorUI", false, eu:WaitForChild("PlayerGui")
local fundo = Instance.new("Frame")
fundo.AnchorPoint, fundo.Position = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 0.8, 0)
fundo.Size, fundo.BackgroundColor3, fundo.BackgroundTransparency = UDim2.fromOffset(220, 12), Color3.new(0, 0, 0), 0.4
fundo.Visible, fundo.Parent = false, gui
Instance.new("UICorner", fundo)
local barra = Instance.new("Frame")
barra.Size, barra.BackgroundColor3, barra.BorderSizePixel, barra.Parent = UDim2.fromScale(0, 1), C.Cor, 0, fundo
Instance.new("UICorner", barra)
local texto = Instance.new("TextLabel")
texto.BackgroundTransparency, texto.Size, texto.Position = 1, UDim2.new(1, 0, 0, 26), UDim2.fromOffset(0, -30)
texto.Font, texto.TextSize, texto.TextColor3 = Enum.Font.GothamBlack, 20, C.CorNucleo
texto.TextStrokeTransparency, texto.Parent = 0.3, fundo

-- ===== Travas de movimento (só no meu personagem) =====
local travas, originais = {}, nil
local function atualizarTravas()
	local hum = eu.Character and eu.Character:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	local menor, atordoado = nil, travas.stun ~= nil
	for _, v in travas do menor = math.min(menor or v, v) end
	if menor then
		originais = originais or { hum, hum.WalkSpeed, hum.JumpPower, hum.JumpHeight }
		hum.WalkSpeed, hum.JumpPower, hum.JumpHeight = menor, 0, 0
		hum.AutoRotate = false
	elseif originais then
		if originais[1] == hum then
			hum.WalkSpeed, hum.JumpPower, hum.JumpHeight = originais[2], originais[3], originais[4]
			hum.AutoRotate = true
		end
		originais = nil
	end
end
local function travar(nome, v) travas[nome] = v; atualizarTravas() end

local function duracoes(a)
	if a.rapido then return C.PreparoCombo, C.CargaCombo end
	return C.Preparo, C.Carga
end

local function limpar(char)
	local a = anims[char]
	if not a then return end
	if a.carga then a.carga.destruir() end
	if a.dash then a.dash() end
	for _, j in a.juntas do j.Transform = CFrame.identity end
	anims[char] = nil
	if char == eu.Character then
		travar("carga", nil)
		fundo.Visible, segurando = false, false
	end
end

local function novaAnim(char, fase, rapido)
	limpar(char)
	local juntas, r6 = P.mapearJuntas(char)
	local a = { fase = fase, t = 0, rapido = rapido, juntas = juntas, r6 = r6 }
	anims[char] = a
	return a
end

local function olharPlano()
	local v = workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)
	local hrp = eu.Character.HumanoidRootPart
	return v.Magnitude > 0.1 and v.Unit or hrp.CFrame.LookVector
end

-- Investida feita no cliente dono (resposta imediata); o servidor valida o acerto
local function investir(a, char, dir)
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char, E.Pasta }
	params.RespectCanCollide = true

	local att = Instance.new("Attachment", hrp)
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0, lv.RelativeTo = att, Enum.ActuatorRelativeTo.World
	lv.MaxForce = hrp.AssemblyMass * 4000
	lv.Parent = hrp
	hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + dir)

	local vel = C.DistanciaInvestida / C.TempoInvestida
	local t0, conn = os.clock(), nil
	local function parar()
		if conn then conn:Disconnect(); conn = nil end
		if lv.Parent then lv:Destroy(); att:Destroy(); hrp.AssemblyLinearVelocity = Vector3.zero end
		a.dash = nil
	end
	conn = RunService.PreSimulation:Connect(function(dt)
		local hit = workspace:Raycast(hrp.Position, dir * (vel * dt + 3), params)
		if os.clock() - t0 >= C.TempoInvestida or hit then return parar() end
		lv.VectorVelocity = dir * vel
	end)
	a.dash = parar
end

local function soltar(char, dir)
	local a = anims[char]
	if not a then a = novaAnim(char, "maximo", false) end
	if a.carga then a.carga.destruir(); a.carga = nil end
	a.fase, a.t = "soco", 0
	E.investida(char, dir, C.TempoInvestida)
	if char == eu.Character then
		fundo.Visible, segurando = false, false
		fovSoco, tremor = 16, 0.6
		investir(a, char, dir)
		evento:FireServer("Soltar", dir)
	end
end

local function pedir(_, estado)
	if estado == Enum.UserInputState.Begin then
		segurando = true
		local char = eu.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 or anims[char] or char:GetAttribute("Atordoado") or os.clock() < recargaAte then
			return Enum.ContextActionResult.Pass
		end
		local ultimo = char:GetAttribute("UltimoAcertoEm")
		local rapido = C.ForcarModoCombo or (ultimo ~= nil and workspace:GetServerTimeNow() - ultimo <= C.JanelaCombo)
		recargaAte = os.clock() + C.Recarga
		local a = novaAnim(char, "preparo", rapido)
		a.carga = E.criarCarga(char)
		travar("carga", C.VelocidadeCarregando)
		fundo.Visible = true
		evento:FireServer("Iniciar")
	elseif estado == Enum.UserInputState.End or estado == Enum.UserInputState.Cancel then
		segurando = false
	end
	return Enum.ContextActionResult.Sink
end
-- Ponte local: o HUD dispara Begin/End para reutilizar a mesma carga e animação.
local playerGui = eu:WaitForChild("PlayerGui")
local oldBridge = playerGui:FindFirstChild("ExtensorHUDInput")
if oldBridge then oldBridge:Destroy() end
local hudInput = Instance.new("BindableEvent")
hudInput.Name = "ExtensorHUDInput"
hudInput.Parent = playerGui
hudInput.Event:Connect(function(estado)
	pedir("HUD", estado)
end)

evento.OnClientEvent:Connect(function(acao, x, y, z)
	if acao == "Inicio" then
		local a = novaAnim(x, "preparo", y)
		a.carga = E.criarCarga(x)
	elseif acao == "Recusado" then
		limpar(eu.Character)
		recargaAte = os.clock() + 0.3
	elseif acao == "Soltar" then
		if x == eu.Character then
			-- soltura automática feita pelo servidor
			local a = anims[x]
			if a and (a.fase == "carga" or a.fase == "maximo" or a.fase == "preparo") then soltar(x, y) end
		elseif x then
			soltar(x, y)
		end
	elseif acao == "Cancelar" then
		limpar(x)
	elseif acao == "Errou" then
		local a = anims[x]
		if a then a.errou = true end
	elseif acao == "Quique" then
		E.quique(x, y)
	elseif acao == "Impacto" then
		local atacante, dir, lista = x, y, z
		if not atacante then return end
		local participa = atacante == eu.Character
		local a = anims[atacante]
		if a then
			a.acertou, a.congelar = true, C.HitStop
			if a.dash then a.dash() end
		end
		for _, item in lista do
			local alvo = item.alvo
			if not alvo then continue end
			local meu = alvo == eu.Character
			participa = participa or meu
			E.impacto(item.pos, dir, alvo, meu or atacante == eu.Character)
			local v = novaAnim(alvo, "atingido", false)
			v.dur = item.dur
			if meu then
				travar("stun", 0)
				task.delay(item.dur, function()
					if anims[alvo] == v or not anims[alvo] then travar("stun", nil) end
				end)
			end
		end
		if participa then tremor, fovSoco = 1.6, -12 end
	end
end)

-- ===== Linha do tempo da animação =====
local function suave(x) x = math.clamp(x, 0, 1); return x * x * (3 - 2 * x) end

local function amostrar(char, a, dt)
	local prep, carga = duracoes(a)
	local t = a.t
	local meu = char == eu.Character

	if a.fase == "preparo" then
		local k = suave(t / prep)
		if a.carga then a.carga.atualizar(0.05 * k, false, dt) end
		if t >= prep then a.fase, a.t = "carga", 0 end
		return P.misturar(P.Neutro, P.Preparo, k), math.min(t / 0.08, 1)

	elseif a.fase == "carga" then
		local k = math.clamp(t / carga, 0, 1)
		-- o braço estende rápido; o corpo vai comprimindo até o limite
		local p = P.misturar(P.Preparo, P.Carga, suave(k / 0.35))
		p = P.misturar(p, P.Maximo, k * k)
		local n = k * k * 2.4
		p.wy += math.noise(os.clock() * 28, 1) * n * 3
		p.bd += Vector3.new(math.noise(os.clock() * 33, 2), math.noise(os.clock() * 31, 3), 0) * n * 0.05
		if a.carga then a.carga.atualizar(k, false, dt) end
		if meu then
			barra.Size = UDim2.fromScale(k, 1)
			barra.BackgroundColor3 = C.Cor:Lerp(C.CorNucleo, k)
			texto.Text = a.rapido and "COMBO!" or "CARREGANDO"
			tremor = math.max(tremor, k * 0.25)
		end
		if t >= carga then
			a.fase, a.t = "maximo", 0
			if a.carga then a.carga.maximo() end
			if meu then texto.Text = "MÁXIMO!"; tremor = 0.8 end
		end
		return p, 1

	elseif a.fase == "maximo" then
		local p = P.misturar(P.Maximo, P.Maximo, 0)
		p.wy += math.noise(os.clock() * 40, 4) * 6
		p.pos += Vector3.new(math.noise(os.clock() * 45, 5), math.noise(os.clock() * 37, 6), 0) * 0.16
		if a.carga then a.carga.atualizar(1, true, dt) end
		if meu and t >= C.MinimoNoMaximo and (not segurando or t >= C.SegurarMaximo) then
			soltar(char, olharPlano())
		end
		return p, 1

	elseif a.fase == "soco" then
		-- aceleração explosiva: o arco inteiro acontece em ~0,1 s
		local k = math.clamp(t / 0.1, 0, 1)
		local p
		if k < 0.45 then
			p = P.misturar(P.Maximo, P.Arranque, (k / 0.45)^2)
		else
			p = P.misturar(P.Arranque, P.Soco, 1 - (1 - (k - 0.45) / 0.55)^3)
		end
		local fim = a.acertou and C.CancelarApos or C.TempoInvestida + 0.04
		if t >= fim then a.fase, a.t = "recuperar", 0 end
		return p, 1

	elseif a.fase == "recuperar" then
		local dur = a.acertou and C.RecuperarAcerto - C.CancelarApos or C.RecuperarErro
		if meu then
			-- acertou: livre imediatamente para continuar o combo
			if a.acertou then travar("carga", nil) end
		end
		local k = math.clamp(t / dur, 0, 1)
		local p = P.misturar(P.Soco, P.Seguir, suave(k / 0.35))
		return p, 1 - suave((k - 0.45) / 0.55), k >= 1

	else -- atingido
		local k = suave(t / 0.07)
		local p = P.misturar(P.Neutro, P.Atingido, k)
		p.rx += math.sin(t * 9) * 5
		local resta = (a.dur or 0.5) - t
		return p, math.clamp(resta / 0.2, 0, 1), resta <= 0
	end
end

RunService.PreSimulation:Connect(function(dt)
	for char, a in anims do
		if not char.Parent then limpar(char); continue end
		if a.congelar and a.congelar > 0 then
			a.congelar -= dt -- hit-stop: pose congelada
		else
			a.t += dt
		end
		local pose, peso, acabou = amostrar(char, a, dt)
		if anims[char] ~= a then continue end
		if acabou then
			limpar(char)
		else
			P.aplicar(a.juntas, a.r6, pose, peso)
		end
	end
end)

-- ===== Câmera: tremor e impacto de FOV =====
RunService:BindToRenderStep("ExtensorCamera", Enum.RenderPriority.Camera.Value + 1, function(dt)
	local cam = workspace.CurrentCamera
	if tremor > 0.01 and C.TremorCamera > 0 then
		local f = tremor * C.TremorCamera
		local t = os.clock() * 35
		cam.CFrame *= CFrame.new(math.noise(t, 0) * f * 0.7, math.noise(0, t) * f * 0.7, 0)
			* CFrame.Angles(0, 0, math.noise(t, t) * f * 0.04)
	end
	tremor *= math.exp(-dt * 7)
	if math.abs(fovSoco) > 0.1 then
		fovBase = fovBase or cam.FieldOfView
		cam.FieldOfView = fovBase + fovSoco
		fovSoco *= math.exp(-dt * 8)
	elseif fovBase then
		cam.FieldOfView, fovBase = fovBase, nil
	end
end)

eu.CharacterAdded:Connect(function()
	travas, originais, recargaAte, segurando = {}, nil, 0, false
	fundo.Visible = false
end)

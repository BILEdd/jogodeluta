local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local mod = ReplicatedStorage:WaitForChild("GolpeEnder")
local C = require(mod:WaitForChild("Config"))
local S = require(mod:WaitForChild("Sequencia"))
local P = require(mod:WaitForChild("Poses"))
local E = require(mod:WaitForChild("Efeitos"))
local evento = mod:WaitForChild("Evento")
local eu = Players.LocalPlayer

local anims = {}
local recarga, tremor, fov = 0, 0, 0
local fovBase = nil
local cine = nil      -- estado da câmera
local travado = nil
local cont = 0

-- ===== Contador de golpes =====
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.Parent = "EnderUI", false, eu:WaitForChild("PlayerGui")
local texto = Instance.new("TextLabel")
texto.BackgroundTransparency, texto.AnchorPoint, texto.Position = 1, Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0.2)
texto.Size, texto.Font, texto.TextSize = UDim2.fromOffset(360, 60), Enum.Font.GothamBlack, 34
texto.TextColor3, texto.TextStrokeColor3, texto.TextStrokeTransparency = C.CorNucleo, C.Cor, 0
texto.Text, texto.Parent = "", gui

local function travar(sim)
	local hum = eu.Character and eu.Character:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	if sim and not travado and hum.WalkSpeed > 0 then
		travado = { hum, hum.WalkSpeed, hum.JumpPower, hum.JumpHeight }
		hum.WalkSpeed, hum.JumpPower, hum.JumpHeight = 0, 0, 0
	elseif not sim and travado then
		if travado[1] == hum then hum.WalkSpeed, hum.JumpPower, hum.JumpHeight = travado[2], travado[3], travado[4] end
		travado = nil
	end
end

local function fimCamera()
	if not cine then return end
	cine = nil
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Custom
	local hum = eu.Character and eu.Character:FindFirstChildOfClass("Humanoid")
	if hum then cam.CameraSubject = hum end
end

local function limpar(char)
	local a = char and anims[char]
	if not a then return end
	for _, j in a.juntas do j.Transform = CFrame.identity end
	anims[char] = nil
	if char == eu.Character then travar(false) end
end

local function animar(char, fase)
	local a = anims[char]
	if not a then
		local juntas, r6 = P.mapearJuntas(char)
		a = { juntas = juntas, r6 = r6 }
		anims[char] = a
	end
	a.fase, a.t, a.i = fase, 0, 1
	return a
end

local function parteAlvo(char, nome)
	if nome == "Head" then return char:FindFirstChild("Head") end
	if nome == "Perna" then return char:FindFirstChild("LeftUpperLeg") or char:FindFirstChild("Left Leg") end
	return char:FindFirstChild(nome) or char:FindFirstChild("Torso")
end

local function punho(char, lado)
	local nome = lado == "D" and "Right" or "Left"
	local p = char:FindFirstChild(nome .. "Hand")
	if p then return p.Position end
	local braco = char:FindFirstChild(nome .. " Arm")
	return braco and (braco.CFrame * CFrame.new(0, -1, 0)).Position or char.HumanoidRootPart.Position
end

local function participa(a, b) return a == eu.Character or b == eu.Character end

local function suave(x) x = math.clamp(x, 0, 1); return x * x * (3 - 2 * x) end

-- ===== Linha do tempo de cada papel =====
local function atacante(a, char, dt)
	local t = a.t
	if a.fase == "ativar" then
		local p = P.misturar(P.Guarda, P.Ativar, suave(t / 0.16))
		p.wy += math.noise(os.clock() * 30) * 4
		return p, math.min(t / 0.1, 1), t > 2
	elseif a.fase == "correr" then
		a.img = (a.img or 0) - dt
		if a.img <= 0 then
			a.img = 0.05
			for _, p in char:GetChildren() do
				if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
					local f = p:Clone()
					f:ClearAllChildren()
					f.Anchored, f.CanCollide, f.CanQuery, f.CanTouch = true, false, false, false
					f.Material, f.Color, f.Transparency = Enum.Material.Neon, C.Cor, 0.65
					if f:IsA("MeshPart") then f.TextureID = "" end
					f.Parent = E.Pasta
					game:GetService("Debris"):AddItem(f, 0.18)
				end
			end
		end
		return P.misturar(P.Ativar, P.Corrida, suave(t / 0.08)), 1, t > 2
	elseif a.fase == "seq" then
		local ant = P.Corrida
		local tAnt = 0
		for i, g in S.golpes do
			if t < g.t then
				local k = (t - tAnt) / (g.t - tAnt)
				if k < 0.5 then
					return P.misturar(ant, P[g.prep], suave(k / 0.5)), 1
				end
				-- o golpe sai quando entra a segunda metade: rastro e aceleração
				if a.i <= i and k > 0.65 then
					a.i = i + 1
					local alvo = a.alvo and parteAlvo(a.alvo, g.alvo)
					if alvo then
						E.rastro(punho(char, g.mao), alvo.Position, char.HumanoidRootPart.CFrame, g.lado, g.forca)
					end
				end
				return P.misturar(P[g.prep], P[g.golpe], ((k - 0.5) / 0.5)^2), 1
			end
			ant, tAnt = P[g.golpe], g.t
		end
		-- carga do golpe final
		local k = math.clamp((t - tAnt) / (S.final - tAnt), 0, 1)
		local p = P.misturar(ant, P.PrepFinal, suave(k / 0.55))
		p.wy += math.noise(os.clock() * 35) * 7 * k
		a.fx = (a.fx or 0) - dt
		if a.fx <= 0 and k < 1 then
			a.fx = 0.07
			local mao = punho(char, "D")
			E.golpe(mao, -char.HumanoidRootPart.CFrame.LookVector, 1, false)
			tremor = math.max(tremor, participa(char, a.alvo) and k * 0.5 or 0)
		end
		return p, 1, t > S.final + 1.5
	elseif a.fase == "final" then
		local k = math.clamp(t / 0.09, 0, 1)
		local p = P.misturar(P.PrepFinal, P.Final, 1 - (1 - k)^3)
		if t > 0.65 then p = P.misturar(P.Final, P.Guarda, suave((t - 0.65) / 0.35)) end
		return p, 1 - suave((t - 0.95) / 0.3), t >= 1.25
	else -- errou
		return P.misturar(P.Corrida, P.Direto, suave(t / 0.12)), 1 - suave((t - 0.4) / 0.4), t >= C.RecuperarErro
	end
end

local function vitima(a, char, dt)
	local t = a.t
	if a.fase == "apanhar" then
		local p, peso = P.V_Guarda, math.min(t / 0.08, 1)
		local antes = P.V_Guarda
		for i, g in S.golpes do
			if t < g.t then break end
			local desde = t - g.t
			-- estalo rápido para a reação e retorno parcial antes do próximo golpe
			local k = desde < 0.05 and desde / 0.05 or 1 - 0.45 * suave((desde - 0.08) / 0.18)
			p = P.misturar(antes, P[g.reacao], k)
			antes = P.misturar(antes, P[g.reacao], 0.55)
			if a.i == i then
				a.i += 1
				local alvo = parteAlvo(char, g.alvo)
				local autor = a.autor
				if alvo and autor then
					local mine = participa(char, autor)
					E.golpe(alvo.Position, char.HumanoidRootPart.CFrame.LookVector * -1, g.forca, mine)
					if mine then
						tremor = math.max(tremor, g.forca * 0.28)
						fov = -g.forca * 1.6
						cont = i
						texto.Text, texto.TextSize = i .. (i == 1 and " GOLPE" or " GOLPES"), 26 + i * 2
					end
				end
			end
		end
		return p, peso, t > S.final + 1.5
	elseif a.fase == "voar" then
		if t < 0.16 then return P.R_Estomago, 1 end -- impacto congelado
		local v = t - 0.16
		local p = P.misturar(P.R_Estomago, P.R_Voando, suave(v / 0.12))
		if v > C.TempoVoo - 0.18 then
			p = P.misturar(P.R_Voando, P.R_Caido, suave((v - C.TempoVoo + 0.18) / 0.18))
		end
		if v >= C.TempoVoo then
			if not a.caiu then
				a.caiu = true
				E.quique(char.HumanoidRootPart.Position - Vector3.new(0, 2.6, 0), Vector3.yAxis)
				if participa(char, a.autor) then tremor = 0.8 end
			end
			local w = v - C.TempoVoo - C.TempoCaido
			p = P.R_Caido
			if w > 0 then
				local k = w / C.TempoLevantar
				if k < 0.5 then
					p = P.misturar(P.R_Caido, P.R_Ajoelhado, suave(k / 0.5))
				else
					p = P.misturar(P.R_Ajoelhado, P.V_Guarda, suave((k - 0.5) / 0.5))
				end
				return p, 1 - suave((k - 0.8) / 0.2), k >= 1
			end
		end
		return p, 1
	end
	return P.V_Guarda, 0, true
end

-- ===== Câmera cinematográfica =====
local function cameraAlvo(dt)
	local c = cine
	local a = c.autor and c.autor:FindFirstChild("HumanoidRootPart")
	if not a then return fimCamera() end
	local v = c.vitima and c.vitima:FindFirstChild("HumanoidRootPart")
	local t = os.clock() - c.t0
	local f = a.CFrame.LookVector
	local lado = a.CFrame.RightVector
	local pos, foco
	if c.plano == "ativar" then
		foco = a.Position + Vector3.new(0, 0.6, 0)
		pos = a.Position + f * (7 - t * 4) + lado * (4 - t * 5) + Vector3.new(0, 0.5, 0)
	elseif c.plano == "correr" or not v then
		foco = a.Position + f * 4
		pos = a.Position - f * 10 + lado * 5 + Vector3.new(0, 3, 0)
	elseif c.plano == "seq" then
		foco = (a.Position + v.Position) / 2 + Vector3.new(0, 0.3, 0)
		local ang = math.sin(t * 1.6) * 0.45
		local dist = 12.5 - math.min(t, 2) * 1.8
		pos = foco + (lado * math.cos(ang) + f * math.sin(ang)) * dist + Vector3.new(0, 1.2 - t * 0.5, 0)
	else
		foco = v.Position:Lerp(a.Position, 0.3)
		local meio = (c.origem or a.Position)
		pos = meio + lado * (13 + t * 3) - f * 5 + Vector3.new(0, 1.5, 0)
	end
	-- não atravessar paredes
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = { c.autor, c.vitima, E.Pasta }
	local hit = workspace:Raycast(foco, pos - foco, rp)
	if hit then pos = hit.Position + (foco - pos).Unit * 0.5 end
	local alvo = CFrame.lookAt(pos, foco)
	c.cf = c.cf and c.cf:Lerp(alvo, 1 - math.exp(-dt * 14)) or alvo
	workspace.CurrentCamera.CFrame = c.cf
end

local function plano(nome, autor, vit)
	if not cine then return end
	cine.plano, cine.t0, cine.autor, cine.vitima = nome, os.clock(), autor, vit
	cine.origem = autor.HumanoidRootPart.Position
end

local function pedir(_, estado)
	if estado ~= Enum.UserInputState.Begin then return Enum.ContextActionResult.Pass end
	local char = eu.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health > 0 and not anims[char] and os.clock() >= recarga and not char:GetAttribute("Atordoado") then
		recarga = os.clock() + 0.5
		local v = workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)
		evento:FireServer("Iniciar", v.Magnitude > 0.1 and v.Unit or char.HumanoidRootPart.CFrame.LookVector)
	end
	return Enum.ContextActionResult.Sink
end
local hudInput = eu:WaitForChild("PlayerGui"):WaitForChild("ComboEnderHUDInput") :: BindableEvent
hudInput.Event:Connect(function(estado)
    pedir("HUD", estado)
end)

evento.OnClientEvent:Connect(function(acao, x, y, z)
	if acao == "Ativar" and x then
		recarga = x == eu.Character and os.clock() + C.Recarga or recarga
		animar(x, "ativar")
		local meu = x == eu.Character
		E.ativar(x, y and C.AtivacaoCombo or C.Ativacao, meu)
		if meu then
			travar(true)
			if C.CameraCinematica then
				cine = { plano = "ativar", t0 = os.clock(), autor = x }
				workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
			end
		end
	elseif acao == "Correr" and x then
		animar(x, "correr")
		E.investida(x, y, 0.18)
		if x == eu.Character then plano("correr", x) end
	elseif acao == "Sequencia" and x and y then
		animar(x, "seq").alvo = y
		animar(y, "apanhar").autor = x
		if y == eu.Character then
			travar(true)
			if C.CameraCinematica then
				cine = { t0 = os.clock() }
				workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
			end
		end
		if participa(x, y) then plano("seq", x, y) end
	elseif acao == "Final" and x and y then
		animar(x, "final")
		animar(y, "voar").autor = x
		local alvo = parteAlvo(y, "UpperTorso")
		if alvo then
			E.rastro(punho(x, "D"), alvo.Position, x.HumanoidRootPart.CFrame, { 0.4, 0 }, 4)
			E.impacto(alvo.Position, z, x, participa(x, y))
			E.golpe(alvo.Position, z, 4, participa(x, y))
			E.ondaDeChoque(CFrame.new(alvo.Position - Vector3.new(0, 2.8, 0)) * CFrame.Angles(math.pi / 2, 0, 0), 20, 0.6, C.Cor, 0.8)
		end
		if participa(x, y) then
			tremor, fov = 2.2, -18
			texto.Text, texto.TextSize = "FINALIZAÇÃO!  " .. (cont + 1) .. " GOLPES", 34
			task.delay(1.4, function() texto.Text = "" end)
			plano("final", x, y)
			local atual = cine
			task.delay(1.15, function() if cine == atual then fimCamera() end end)
		end
	elseif acao == "Parede" then
		E.quique(x, y)
	elseif acao == "Errou" and x then
		animar(x, "errou")
		if x == eu.Character then fimCamera() end
	elseif acao == "Cancelar" and x then
		limpar(x)
		if x == eu.Character then fimCamera(); texto.Text = "" end
	elseif acao == "Recusado" then
		recarga = os.clock() + 0.3
	end
end)

RunService.PreSimulation:Connect(function(dt)
	for char, a in anims do
		if not char.Parent or not char:FindFirstChild("HumanoidRootPart") then anims[char] = nil; continue end
		a.t += dt
		local ehVitima = a.fase == "apanhar" or a.fase == "voar"
		local pose, peso, fim = (ehVitima and vitima or atacante)(a, char, dt)
		if fim then
			limpar(char)
		else
			-- aplica por último, por cima de outras animações
			task.defer(function()
				if anims[char] == a then P.aplicar(a.juntas, a.r6, pose, peso) end
			end)
		end
	end
end)

RunService:BindToRenderStep("EnderCamera", Enum.RenderPriority.Camera.Value + 2, function(dt)
	local cam = workspace.CurrentCamera
	if cine and cine.plano then cameraAlvo(dt) end
	if tremor > 0.01 and C.TremorCamera > 0 then
		local f, t = tremor * C.TremorCamera, os.clock() * 37
		cam.CFrame *= CFrame.new(math.noise(t, 0) * f * 0.6, math.noise(0, t) * f * 0.6, 0) * CFrame.Angles(0, 0, math.noise(t, t) * f * 0.035)
	end
	tremor *= math.exp(-dt * 8)
	if math.abs(fov) > 0.1 then
		fovBase = fovBase or cam.FieldOfView
		cam.FieldOfView = fovBase + fov
		fov *= math.exp(-dt * 9)
	elseif fovBase then
		cam.FieldOfView, fovBase = fovBase, nil
	end
end)

eu.CharacterAdded:Connect(function()
	travado, texto.Text = nil, ""
	fimCamera()
end)

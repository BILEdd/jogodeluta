local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local mod = ReplicatedStorage:WaitForChild("GolpeCounter")
local C = require(mod:WaitForChild("Config"))
local T = require(mod:WaitForChild("Tempos"))
local P = require(mod:WaitForChild("Poses"))
local E = require(mod:WaitForChild("Efeitos"))
local evento = mod:WaitForChild("Evento")
local eu = Players.LocalPlayer

local anims, luvas = {}, {}
local recarga, tremor, fov = 0, 0, 0
local fovBase, cine, lento = nil, nil, nil

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.Parent = "CounterUI", false, eu:WaitForChild("PlayerGui")
local texto = Instance.new("TextLabel")
texto.BackgroundTransparency, texto.AnchorPoint, texto.Position = 1, Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0.18)
texto.Size, texto.Font, texto.TextSize = UDim2.fromOffset(380, 56), Enum.Font.GothamBlack, 36
texto.TextColor3, texto.TextStrokeColor3, texto.TextStrokeTransparency = C.CorNucleo, C.Cor, 0
texto.Text, texto.Parent = "", gui

local function suave(x) x = math.clamp(x, 0, 1); return x * x * (3 - 2 * x) end
local function raizDe(c) return c and c:FindFirstChild("HumanoidRootPart") end
local function participa(a, b) return a == eu.Character or b == eu.Character end

local function maoDe(char, nome)
	return char:FindFirstChild(nome .. "Hand") or char:FindFirstChild(nome .. " Arm")
end

-- ===== Luvas de boxe (visuais) =====
local function tirarLuvas(char)
	for _, p in luvas[char] or {} do p:Destroy() end
	luvas[char] = nil
end
local function porLuvas(char)
	tirarLuvas(char)
	luvas[char] = {}
	for _, lado in { "Left", "Right" } do
		local mao = maoDe(char, lado)
		if mao then
			local l = Instance.new("Part")
			l.Shape, l.Size, l.Color = Enum.PartType.Ball, Vector3.one * 1.15, C.Luvas
			l.Material, l.CanCollide, l.CanQuery, l.CanTouch, l.Massless = Enum.Material.SmoothPlastic, false, false, false, true
			local w = Instance.new("Weld")
			w.Part0, w.Part1 = mao, l
			w.C0 = CFrame.new(0, mao.Name:find("Arm") and -1 or -0.15, 0)
			w.Parent = l
			l.Parent = E.Pasta
			table.insert(luvas[char], l)
		end
	end
end

local function fimCamera()
	if not cine then return end
	local c = cine
	cine = nil
	local cam = workspace.CurrentCamera
	local r = raizDe(eu.Character)
	if r then
		local frente = c.def == eu.Character and c.dir or -c.dir
		cam.CFrame = CFrame.lookAt(r.Position - frente * 13 + Vector3.new(0, 5, 0), r.Position + frente * 4)
	end
	cam.CameraType = Enum.CameraType.Custom
	local hum = eu.Character and eu.Character:FindFirstChildOfClass("Humanoid")
	if hum then cam.CameraSubject = hum end
end

local function fimLento()
	if not lento then return end
	local cc = lento
	lento = nil
	TweenService:Create(cc, TweenInfo.new(0.2), { Saturation = 0, Brightness = 0, TintColor = Color3.new(1, 1, 1) }):Play()
	Debris:AddItem(cc, 0.22)
end

local function limpar(char)
	local a = char and anims[char]
	if not a then return end
	for _, j in a.juntas do j.Transform = CFrame.identity end
	anims[char] = nil
	tirarLuvas(char)
end

local function animar(char, fase)
	local a = anims[char]
	if not a then
		local juntas, r6 = P.mapearJuntas(char)
		a = { juntas = juntas, r6 = r6 }
		anims[char] = a
	end
	a.fase, a.t = fase, 0
	return a
end

local function ik(char, lado, ponto)
	local braco = char:FindFirstChild(lado .. "UpperArm")
	local r6 = not braco
	braco = braco or char:FindFirstChild(lado .. " Arm")
	local raiz = raizDe(char)
	if not braco or not raiz or not ponto then return nil end
	local ombro = (braco.CFrame * CFrame.new(0, r6 and 0.5 or braco.Size.Y * 0.35, 0)).Position
	local v = raiz.CFrame:VectorToObjectSpace(ponto - ombro)
	if v.Magnitude < 0.05 then return nil end
	local dir = v.Unit
	if r6 then return dir, 0 end
	local meio = math.acos(math.clamp(v.Magnitude / 1.95, 0.25, 1))
	local baixo = Vector3.new(0, -1, 0) - dir * -dir.Y
	baixo = baixo.Magnitude > 0.05 and baixo.Unit or Vector3.zAxis
	return dir * math.cos(meio) + baixo * math.sin(meio), math.deg(meio * 2)
end

local function braco(p, dir, cot, peso)
	if not dir then return end
	p.bd = p.bd:Lerp(dir, peso)
	p.be += (cot - p.be) * peso
end

-- ===== Linha do tempo =====
local function defensor(a, char)
	local t = a.t
	if a.fase == "postura" then
		local p = P.misturar(P.Guarda, P.B_Guarda, suave(t / 0.07))
		p.pos += Vector3.new(math.sin(t * 16) * 0.12, math.abs(math.sin(t * 16)) * -0.08, 0) -- ginga
		return p, math.min(t / 0.05, 1), t > 1
	elseif a.fase == "falhou" then
		local p = P.misturar(P.B_Guarda, P.Guarda, suave(t / 0.3))
		return p, 1 - suave((t - 0.25) / 0.25), t >= C.RecuperarErro
	end
	-- contra: esquiva -> carga -> soco -> recuperação, numa única curva
	local p
	if t < T.esquiva then
		p = P.misturar(P.B_Guarda, P.B_Esquiva, 1 - (1 - t / T.esquiva)^3)
	elseif t < T.carga then
		p = P.misturar(P.B_Esquiva, P.B_Carga, suave((t - T.esquiva) / (T.carga - T.esquiva)))
	elseif t < T.impacto then
		local k = ((t - T.carga) / (T.impacto - T.carga))^2.4
		p = P.misturar(P.B_Carga, P.B_Soco, k)
		local cabeca = a.alvo and a.alvo:FindFirstChild("Head")
		if cabeca then
			local d, c = ik(char, "Right", cabeca.Position - Vector3.new(0, 0.25, 0) + raizDe(a.alvo).CFrame.LookVector * 0.55)
			braco(p, d, c or 0, k)
		end
	else
		local v = t - T.impacto
		if v < T.hitstop then
			p = table.clone(P.B_Soco)
			if a.bd then p.bd, p.be = a.bd, a.be end
			p.pos += Vector3.new(math.noise(t * 70) * 0.08, 0, 0)
		else
			local q = v - T.hitstop
			p = P.misturar(P.B_Soco, P.B_Seguir, 1 - (1 - math.clamp(q / 0.12, 0, 1))^3)
			if q > 0.18 then p = P.misturar(P.B_Seguir, P.B_Guarda, suave((q - 0.18) / 0.3)) end
		end
		return p, 1 - suave((t - 1.05) / 0.25), t >= 1.3
	end
	a.bd, a.be = p.bd, p.be
	return p, 1
end

local function agressor(a, char)
	local t = a.t
	if a.fase == "atacando" then
		local p = t < 0.06 and P.misturar(P.Guarda, P.K_Prep, t / 0.06)
			or P.misturar(P.K_Prep, P.K_Soco, ((t - 0.06) / 0.1)^2)
		-- o punho passa raspando por onde a cabeça estava
		local d, c = ik(char, "Right", a.ponto)
		if t > 0.06 then braco(p, d, c or 0, suave((t - 0.06) / 0.1)) end
		if t > T.esquiva + 0.05 then p.rx -= 10 * suave((t - 0.18) / 0.2) end -- desequilibra
		if t >= T.impacto then
			local v = t - T.impacto
			p = P.misturar(p, P.K_Rosto, math.clamp(v / 0.045, 0, 1))
			if v < T.hitstop then p.pos += Vector3.new(math.noise(t * 80) * 0.18, 0, 0) end
		end
		return p, math.min(t / 0.04, 1), t > 2
	end
	-- voando / caído
	if t > 0.15 and char:GetAttribute("ExtensorSeq") ~= char:GetAttribute("ContraSeq") then
		return P.V_Guarda, 0, true -- outro golpe assumiu o alvo
	end
	if not a.queda then
		local p = P.misturar(P.K_Rosto, P.R_Voando, suave(t / 0.2))
		p = P.misturar(p, P.R_Caido, suave((t - 0.3) / 0.35))
		return p, 1, t > 2.5
	end
	local q = t - a.queda
	local p = P.R_Caido
	local k = (q - 0.7) / 0.5
	if k > 0 then
		p = P.misturar(P.R_Caido, P.R_Ajoelhado, suave(k / 0.5))
		if k > 0.5 then p = P.misturar(P.R_Ajoelhado, P.V_Guarda, suave((k - 0.5) / 0.5)) end
	end
	return p, 1 - suave((k - 0.8) / 0.2), k >= 1
end

local function imagem(char, cor)
	for _, p in char:GetChildren() do
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
			local f = p:Clone()
			if f then
				f:ClearAllChildren()
				f.Anchored, f.CanCollide, f.CanQuery, f.CanTouch = true, false, false, false
				f.Material, f.Color, f.Transparency = Enum.Material.Neon, cor, 0.55
				if f:IsA("MeshPart") then f.TextureID = "" end
				f.Parent = E.Pasta
				TweenService:Create(f, TweenInfo.new(0.22), { Transparency = 1 }):Play()
				Debris:AddItem(f, 0.23)
			end
		end
	end
end

local function disparar(def, atk, dir)
	local cabeca = def:FindFirstChild("Head")
	local ponto = cabeca and cabeca.Position - dir * 0.7
	local meu = participa(def, atk)
	porLuvas(def)
	animar(def, "contra").alvo = atk
	animar(atk, "atacando").ponto = ponto
	E.som("Esquiva", raizDe(def))
	if meu then
		texto.Text = "COUNTER!"
		if C.CameraCinematica then
			cine = { def = def, atk = atk, dir = dir, t0 = os.clock() }
			workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
		end
		lento = Instance.new("ColorCorrectionEffect")
		lento.Saturation, lento.Brightness, lento.TintColor = -0.75, -0.08, Color3.fromRGB(190, 210, 255)
		lento.Parent = game:GetService("Lighting")
		Debris:AddItem(lento, 2)
	end
	task.spawn(function() -- rastros da esquiva, do soco que passa e do contra
		local t0, ultimo = os.clock(), 0
		while os.clock() - t0 < T.impacto and anims[def] do
			local t = os.clock() - t0
			if os.clock() - ultimo > 0.035 then
				ultimo = os.clock()
				if t < T.carga then imagem(def, C.CorExtra) end
				local m = maoDe(def, "Right")
				local am = maoDe(atk, "Right")
				if t > 0.07 and t < 0.2 and am and ponto then
					E.rastro(am.Position + dir * 1.4, am.Position - dir * 0.8, raizDe(atk).CFrame, { 0, 0.2 }, 3)
				end
				if t > T.carga and m then
					E.rastro(m.Position - dir * 1.6 - Vector3.new(0, 0.8, 0), m.Position, raizDe(def).CFrame, { 0.8, -0.4 }, 4)
				end
			end
			task.wait()
		end
	end)
end

local function impacto(def, atk)
	local cabeca = atk:FindFirstChild("Head")
	local r = raizDe(def)
	if not cabeca or not r then return end
	local pos, dir = cabeca.Position, r.CFrame.LookVector
	local meu = participa(def, atk)
	fimLento()
	E.impacto(pos, dir, atk, meu)
	E.golpe(pos, dir, 4, meu)
	E.ondaDeChoque(CFrame.lookAt(pos + dir * 2.5, pos + dir * 4), 10, 0.4, C.CorNucleo, 0.6)
	E.som("Impacto", raizDe(atk))
	if meu then tremor, fov = 2, -20 end
end

-- ===== Entrada =====
local function pedir(_, estado)
	if estado ~= Enum.UserInputState.Begin then return Enum.ContextActionResult.Pass end
	local char = eu.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health > 0 and not anims[char] and os.clock() >= recarga then
		recarga = os.clock() + 0.4
		evento:FireServer("Postura") -- permitido mesmo apanhando (reversal)
	end
	return Enum.ContextActionResult.Sink
end
local hudInput = eu:WaitForChild("PlayerGui"):WaitForChild("ComboCounterHUDInput") :: BindableEvent
hudInput.Event:Connect(function(estado)
    pedir("HUD", estado)
end)

evento.OnClientEvent:Connect(function(acao, x, y, z)
	if acao == "Postura" and x then
		porLuvas(x)
		animar(x, "postura")
		E.som("Postura", raizDe(x))
		local r = raizDe(x)
		E.ondaDeChoque(CFrame.new(r.Position - Vector3.new(0, 2.7, 0)) * CFrame.Angles(math.pi / 2, 0, 0), 4, y, z and C.Cor or C.CorExtra, 0.2)
		if x == eu.Character and z then texto.Text = "REVERSAL!" end
	elseif acao == "Falhou" and x and anims[x] then
		animar(x, "falhou")
		if x == eu.Character then
			texto.Text = ""
			recarga = os.clock() + C.RecargaErro
		end
	elseif acao == "Disparar" and x and y then
		disparar(x, y, z)
		if x == eu.Character then recarga = os.clock() + C.RecargaAcerto end
	elseif acao == "Queda" and x and raizDe(x) then
		local a = anims[x]
		if a and a.fase == "voando" then a.queda = a.t end
		E.quique(raizDe(x).Position - Vector3.new(0, 2.6, 0), Vector3.yAxis)
		E.som("Queda", raizDe(x))
	elseif acao == "Parede" then
		E.quique(x, y)
	elseif acao == "Cancelar" and x then
		limpar(x)
		if cine and (cine.def == x or cine.atk == x) then fimCamera(); fimLento(); texto.Text = "" end
	elseif acao == "Recusado" then
		recarga = os.clock() + 0.3
	end
end)

RunService.PreSimulation:Connect(function(dt)
	for char, a in anims do
		if not raizDe(char) then anims[char] = nil; tirarLuvas(char); continue end
		local antes = a.t
		a.t += dt
		if a.fase == "contra" then
			if antes < T.impacto and a.t >= T.impacto and a.alvo then impacto(char, a.alvo) end
			local solta = T.impacto + T.hitstop
			if antes < solta and a.t >= solta and a.alvo and anims[a.alvo] then
				animar(a.alvo, "voando")
				if participa(char, a.alvo) then
					task.delay(0.4, fimCamera)
					task.delay(0.9, function() texto.Text = "" end)
				end
			end
		end
		local ehDef = a.fase == "postura" or a.fase == "falhou" or a.fase == "contra"
		local pose, peso, fim = (ehDef and defensor or agressor)(a, char)
		if fim then
			limpar(char)
		else
			task.defer(function()
				if anims[char] == a then P.aplicar(a.juntas, a.r6, pose, peso) end
			end)
		end
	end
end)

RunService:BindToRenderStep("CounterCamera", Enum.RenderPriority.Camera.Value + 4, function(dt)
	local cam = workspace.CurrentCamera
	if cine then
		local d, a = raizDe(cine.def), raizDe(cine.atk)
		if d and a then
			local t = os.clock() - cine.t0
			local foco = d.Position + cine.dir * 1.5 + Vector3.new(0, 1.1, 0)
			local lado = cine.dir:Cross(Vector3.yAxis)
			local dist = t < T.impacto and 9 - t * 7 or 8 + (t - T.impacto) * 7
			local pos = foco + lado * dist - cine.dir * (3 - math.min(t, 0.6) * 4) + Vector3.new(0, -0.2, 0)
			local rp = RaycastParams.new()
			rp.FilterType = Enum.RaycastFilterType.Exclude
			rp.FilterDescendantsInstances = { cine.def, cine.atk, E.Pasta }
			local hit = workspace:Raycast(foco, pos - foco, rp)
			if hit then pos = hit.Position + (foco - pos).Unit * 0.5 end
			cine.cf = (cine.cf or cam.CFrame):Lerp(CFrame.lookAt(pos, foco), 1 - math.exp(-dt * 16))
			cam.CFrame = cine.cf
		else
			fimCamera()
		end
	end
	if tremor > 0.01 and C.TremorCamera > 0 then
		local f, t = tremor * C.TremorCamera, os.clock() * 37
		cam.CFrame *= CFrame.new(math.noise(t, 0) * f * 0.55, math.noise(0, t) * f * 0.55, 0) * CFrame.Angles(0, 0, math.noise(t, t) * f * 0.04)
	end
	tremor *= math.exp(-dt * 7)
	if math.abs(fov) > 0.1 then
		fovBase = fovBase or cam.FieldOfView
		cam.FieldOfView = fovBase + fov
		fov *= math.exp(-dt * 7)
	elseif fovBase then
		cam.FieldOfView, fovBase = fovBase, nil
	end
end)

eu.CharacterAdded:Connect(function()
	texto.Text, recarga = "", 0
	fimLento()
	fimCamera()
end)

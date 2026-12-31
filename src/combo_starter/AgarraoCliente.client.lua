local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local mod = ReplicatedStorage:WaitForChild("GolpeAgarrao")
local C = require(mod:WaitForChild("Config"))
local S = require(mod:WaitForChild("Sequencia"))
local P = require(mod:WaitForChild("Poses"))
local E = require(mod:WaitForChild("Efeitos"))
local evento = mod:WaitForChild("Evento")
local eu = Players.LocalPlayer

local anims = {}
local recarga, tremor, fov = 0, 0, 0
local fovBase, cine = nil, nil

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.Parent = "AgarraoUI", false, eu:WaitForChild("PlayerGui")
local texto = Instance.new("TextLabel")
texto.BackgroundTransparency, texto.AnchorPoint, texto.Position = 1, Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0.18)
texto.Size, texto.Font, texto.TextSize = UDim2.fromOffset(360, 56), Enum.Font.GothamBlack, 30
texto.TextColor3, texto.TextStrokeColor3, texto.TextStrokeTransparency = C.CorNucleo, C.CorExtra, 0
texto.Text, texto.Parent = "", gui

local function suave(x) x = math.clamp(x, 0, 1); return x * x * (3 - 2 * x) end
local function participa(a, b) return a == eu.Character or b == eu.Character end
local function raizDe(c) return c and c:FindFirstChild("HumanoidRootPart") end

-- ===== Câmera lateral =====
local function fimCamera()
	if not cine then return end
	local c = cine
	cine = nil
	local cam = workspace.CurrentCamera
	local r = raizDe(eu.Character)
	-- devolve a câmera atrás do jogador, já virada para o adversário (para continuar o combo)
	if r then
		local frente = c.autor == eu.Character and c.dir or -c.dir
		cam.CFrame = CFrame.lookAt(r.Position - frente * 13 + Vector3.new(0, 5, 0), r.Position + frente * 3)
	end
	cam.CameraType = Enum.CameraType.Custom
	local hum = eu.Character and eu.Character:FindFirstChildOfClass("Humanoid")
	if hum then cam.CameraSubject = hum end
end

local function atualizarCamera(dt)
	local a, v = raizDe(cine.autor), raizDe(cine.vitima)
	if not a or not v then return fimCamera() end
	local foco = (a.Position + v.Position) / 2 + Vector3.new(0, 0.4, 0)
	local t = os.clock() - cine.t0
	local lado = a.CFrame.RightVector
	local dist = 10.5 - math.min(t, 1.8) * 1.3
	local pos = foco + lado * dist - a.CFrame.LookVector * 1.5 + Vector3.new(0, 1, 0)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = { cine.autor, cine.vitima, E.Pasta }
	local hit = workspace:Raycast(foco, pos - foco, rp)
	if hit then pos = hit.Position + (foco - pos).Unit * 0.5 end
	local alvo = CFrame.lookAt(pos, foco)
	cine.cf = (cine.cf or workspace.CurrentCamera.CFrame):Lerp(alvo, 1 - math.exp(-dt * 11))
	workspace.CurrentCamera.CFrame = cine.cf
end

-- ===== Animação =====
local function limpar(char)
	local a = char and anims[char]
	if not a then return end
	for _, j in a.juntas do j.Transform = CFrame.identity end
	anims[char] = nil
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

-- cinemática inversa: direção do braço e dobra do cotovelo para o punho chegar ao ponto
local function ik(char, lado, ponto)
	local nome = lado == "D" and "Right" or "Left"
	local braco = char:FindFirstChild(nome .. "UpperArm")
	local r6 = not braco
	braco = braco or char:FindFirstChild(nome .. " Arm")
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

local function ombroDe(vitima, lado) -- mão direita segura o ombro esquerdo do alvo
	local t = vitima:FindFirstChild("UpperTorso") or vitima:FindFirstChild("Torso")
	if not t then return nil end
	local x = (lado == "D" and -1 or 1) * t.Size.X * 0.4
	return (t.CFrame * CFrame.new(x, t.Size.Y * 0.3, -t.Size.Z / 2)).Position
end

local function barriga(vitima, g)
	local t = vitima:FindFirstChild("LowerTorso")
	if t then return (t.CFrame * CFrame.new(g.x, g.y + 0.2, -t.Size.Z / 2 - 0.05)).Position end
	t = vitima:FindFirstChild("Torso")
	return t and (t.CFrame * CFrame.new(g.x, g.y - 0.5, -0.55)).Position or nil
end

local function misturaBraco(p, lado, dir, cot, peso)
	if not dir then return end
	local d, c = lado == "D" and "bd" or "ed", lado == "D" and "be" or "ee"
	p[d] = p[d]:Lerp(dir, peso)
	p[c] += (cot - p[c]) * peso
end

local function recuo(lado, forca) -- braço puxado para trás antes do soco
	local s = lado == "D" and 1 or -1
	return Vector3.new(s * (0.45 + forca * 0.08), -0.75 + forca * 0.08, 0.3 + forca * 0.22), 105 - forca * 8
end

local function sequencia(a, char)
	local t, vit = a.t, a.alvo
	local idx, tAnt = #S.golpes + 1, 0
	for i, g in S.golpes do
		if t < g.t then idx = i; break end
		tAnt = g.t
	end
	local g, ant = S.golpes[idx], S.golpes[idx - 1]
	local p = table.clone(P.A_Base)
	local k = g and math.clamp((t - tAnt) / (g.t - tAnt), 0, 1) or math.clamp((t - tAnt) / (S.puxar - tAnt), 0, 1)

	-- o corpo gira junto: ombro que bate vai para trás e depois para a frente
	local function giro(h, fase) return (h.mao == "D" and 1 or -1) * (fase == "golpe" and 1 or -1) * (8 + h.forca * 9) end
	local de = ant and giro(ant, "golpe") or 0
	if g then
		if k < 0.55 then
			p.wy = de + (giro(g, "prep") - de) * suave(k / 0.55)
		else
			p.wy = giro(g, "prep") + (giro(g, "golpe") - giro(g, "prep")) * ((k - 0.55) / 0.45)^2
		end
		p.pos += Vector3.new(0, -0.12 * g.forca, -0.08 * g.forca) * suave(k)
		p.rx -= g.forca * 3
	else
		p.wy = de * (1 - suave(k))
	end

	for _, lado in { "D", "E" } do
		local segurar, sc = ik(char, lado, ombroDe(vit, lado))
		misturaBraco(p, lado, segurar, sc or 0, 1)
		if g and g.mao == lado then
			local rd, rc = recuo(lado, g.forca)
			if k < 0.55 then
				misturaBraco(p, lado, rd, rc, suave(k / 0.55))
			else
				misturaBraco(p, lado, rd, rc, 1)
				local d, c = ik(char, lado, barriga(vit, g))
				misturaBraco(p, lado, d, c or 0, ((k - 0.55) / 0.45)^2)
			end
		elseif ant and ant.mao == lado and (t - tAnt) < 0.13 then
			local d, c = ik(char, lado, barriga(vit, ant))
			misturaBraco(p, lado, d, c or 0, 1 - suave((t - tAnt - 0.025) / 0.1))
		end
	end
	return p
end

local function atacante(a, char, dt)
	local t = a.t
	if a.fase == "aproximar" then
		local p = P.misturar(P.Guarda, P.A_Alcancar, suave(t / 0.14))
		p.qe += math.sin(t * 38) * 18
		p.qd -= math.sin(t * 38) * 18
		return p, math.min(t / 0.08, 1), t > 1.5
	elseif a.fase == "segurar" then
		local p = sequencia(a, char)
		if t < 0.14 then p = P.misturar(P.A_Alcancar, p, suave(t / 0.14)) end
		return p, 1, t > S.puxar + 1
	elseif a.fase == "arremesso" then
		local T = C.TempoErguer
		if t < T then
			local p = P.misturar(P.A_Base, P.A_Erguer, suave((t - 0.12) / (T - 0.12)))
			if t < 0.12 then p.pos += Vector3.new(0, -0.6 * suave(t / 0.12), 0) end
			for _, lado in { "D", "E" } do
				local d, c = ik(char, lado, ombroDe(a.alvo, lado))
				misturaBraco(p, lado, d, c or 0, 1)
			end
			return p, 1
		end
		local v = t - T
		local p = P.misturar(P.A_Erguer, P.A_Lancar, 1 - (1 - math.clamp(v / 0.1, 0, 1))^3)
		if v > 0.25 then p = P.misturar(P.A_Lancar, P.Guarda, suave((v - 0.25) / 0.2)) end
		-- o peso solta cedo para você poder continuar o combo
		return p, 1 - suave((v - 0.14) / 0.18), v >= 0.34
	else -- errou
		return P.misturar(P.A_Alcancar, P.A_Lancar, suave(t / 0.15) * 0.6), 1 - suave((t - 0.35) / 0.3), t >= C.RecuperarErro
	end
end

local function vitima(a, char, dt)
	local t = a.t
	if a.fase == "preso" then
		local p = P.misturar(P.V_Guarda, P.V_Preso, suave(t / 0.1))
		for i, g in S.golpes do
			if t < g.t then break end
			local desde = t - g.t
			local k = desde < 0.035 and desde / 0.035 or 1 - 0.75 * suave((desde - 0.06) / 0.14)
			local forte = 0.55 + 0.2 * g.forca
			p = P.misturar(p, P.V_Soco, k * forte)
			p.wy += (g.mao == "D" and 1 or -1) * k * (6 + 4 * g.forca)
			if g.forca == 3 then p.pos += Vector3.new(0, 0.55 * k, 0) end -- tira do chão
			p.pos += Vector3.new(math.noise(t * 60, i) * 0.25 * math.max(1 - desde / 0.1, 0), 0, 0)
		end
		return p, 1, t > S.puxar + 1
	else -- voar
		if t > C.TempoErguer + 0.15 and char:GetAttribute("ExtensorSeq") ~= char:GetAttribute("AgarraoSeq") then
			return P.V_Guarda, 0, true -- outro golpe assumiu o alvo
		end
		local p = P.misturar(P.V_Preso, P.R_Voando, suave((t - 0.12) / 0.2))
		if not a.quique then
			local k = math.clamp((t - 0.12) / (C.TempoErguer + 0.3), 0, 1)
			p.rx = p.rx + (448 - p.rx) * suave(k) -- cambalhota completa até cair de costas
			p.pos += Vector3.new(0, -1.6 * suave((k - 0.8) / 0.2), 0)
			return p, 1, t > 3
		end
		local q = t - a.quique
		local fim = 0.2 + C.TempoSuspenso
		if q < fim then
			local r = P.misturar(P.R_Caido, P.R_Voando, suave(q / 0.14))
			r.rx += math.sin(q * 5) * 8
			return r, 1
		end
		local k = (q - fim) / 0.5
		local r = P.misturar(P.R_Caido, P.R_Ajoelhado, suave(k / 0.5))
		if k > 0.5 then r = P.misturar(P.R_Ajoelhado, P.V_Guarda, suave((k - 0.5) / 0.5)) end
		if k < 0.15 then r = P.misturar(P.R_Voando, r, suave(k / 0.15)) end
		return r, 1 - suave((k - 0.8) / 0.2), k >= 1
	end
end

-- impacto de cada soco: calculado no cliente do ponto real do abdômen
local function impactoSoco(autor, vit, i)
	local g = S.golpes[i]
	local r = raizDe(autor)
	local pos = barriga(vit, g)
	if not r or not pos then return end
	local dir = r.CFrame.LookVector
	E.golpe(pos, dir, g.forca, participa(autor, vit))
	E.som(g.forca == 1 and "SocoLeve" or g.forca == 2 and "SocoMedio" or "SocoPesado", raizDe(vit) or r)
	-- estrela branca no ponto de contato e explosão atravessando as costas
	for _, ang in { 0, math.pi / 2, math.pi / 4, -math.pi / 4 } do
		E.rastro(pos, pos + (r.CFrame.RightVector * math.cos(ang) + Vector3.yAxis * math.sin(ang)) * g.forca * 0.9,
			r.CFrame, { 0, 0 }, 3)
	end
	if g.forca >= 2 then E.ondaDeChoque(CFrame.lookAt(pos + dir * 1.6, pos + dir * 3), g.forca * 1.5, 0.22, C.CorExtra, 0.2) end
	if participa(autor, vit) then
		tremor = math.max(tremor, g.forca * 0.3)
		fov = -g.forca * 1.5
		texto.Text, texto.TextSize = i .. (i == 1 and " GOLPE" or " GOLPES"), 24 + i * 2
	end
end

local function pedir(_, estado)
	if estado ~= Enum.UserInputState.Begin then return Enum.ContextActionResult.Pass end
	local char = eu.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health > 0 and not anims[char] and os.clock() >= recarga and not char:GetAttribute("Atordoado") then
		recarga = os.clock() + 0.4
		local v = workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)
		evento:FireServer("Iniciar", v.Magnitude > 0.1 and v.Unit or char.HumanoidRootPart.CFrame.LookVector)
	end
	return Enum.ContextActionResult.Sink
end
local hudInput = eu:WaitForChild("PlayerGui"):WaitForChild("ComboStarterHUDInput") :: BindableEvent
hudInput.Event:Connect(function(estado)
    pedir("HUD", estado)
end)

evento.OnClientEvent:Connect(function(acao, x, y, z)
	if acao == "Aproximar" and x then
		if x == eu.Character then
			recarga = os.clock() + C.Recarga
			texto.Text = z and "EXTENDER!" or ""
			texto.TextSize = 30
		end
		animar(x, "aproximar")
		E.investida(x, y, 0.16)
		E.som("Avanco", raizDe(x))
	elseif acao == "Agarrar" and x and y then
		animar(x, "segurar").alvo = y
		animar(y, "preso").autor = x
		E.som("Agarrar", raizDe(y))
		for _, lado in { "D", "E" } do
			local p = ombroDe(y, lado)
			if p then E.golpe(p, z, 1, false) end
		end
		if participa(x, y) then
			tremor = 0.5
			if C.CameraCinematica then
				cine = { autor = x, vitima = y, dir = z, t0 = os.clock() }
				workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
			end
		end
	elseif acao == "Arremesso" and x and y then
		animar(x, "arremesso").alvo = y
		animar(y, "voar").autor = x
		task.delay(C.TempoErguer, function()
			local v = raizDe(y)
			if not v then return end
			E.som("Arremesso", v)
			E.impacto(v.Position, z, y, participa(x, y))
			if participa(x, y) then
				tremor, fov = 1.6, -14
				task.delay(C.LivreApos, fimCamera)
				task.delay(1.2, function() texto.Text = "" end)
			end
		end)
	elseif acao == "Quique" and x and raizDe(x) then
		local a = anims[x]
		if a and a.fase == "voar" then a.quique = a.t end
		local pe = raizDe(x).Position - Vector3.new(0, 2.6, 0)
		E.quique(pe, Vector3.yAxis)
		E.ondaDeChoque(CFrame.new(pe) * CFrame.Angles(math.pi / 2, 0, 0), 13, 0.45, C.CorNucleo, 0.6)
		E.som("Queda", raizDe(x))
		if x == eu.Character or (a and a.autor == eu.Character) then tremor = 1 end
	elseif acao == "Parede" then
		E.quique(x, y)
		E.som("SocoPesado", workspace.Terrain)
	elseif acao == "Errou" and x then
		animar(x, "errou")
	elseif acao == "Cancelar" and x then
		limpar(x)
		if cine and (cine.autor == x or cine.vitima == x) then fimCamera(); texto.Text = "" end
	elseif acao == "Recusado" then
		recarga = os.clock() + 0.3
	end
end)

RunService.PreSimulation:Connect(function(dt)
	for char, a in anims do
		if not raizDe(char) then anims[char] = nil; continue end
		local antes = a.t
		a.t += dt
		if a.fase == "preso" and a.autor then
			for i, g in S.golpes do
				if antes < g.t and a.t >= g.t then impactoSoco(a.autor, char, i) end
			end
		end
		local ehVitima = a.fase == "preso" or a.fase == "voar"
		local pose, peso, fim = (ehVitima and vitima or atacante)(a, char, dt)
		if fim then
			limpar(char)
		else
			task.defer(function()
				if anims[char] == a then P.aplicar(a.juntas, a.r6, pose, peso) end
			end)
		end
	end
end)

RunService:BindToRenderStep("AgarraoCamera", Enum.RenderPriority.Camera.Value + 3, function(dt)
	local cam = workspace.CurrentCamera
	if cine then atualizarCamera(dt) end
	if tremor > 0.01 and C.TremorCamera > 0 then
		local f, t = tremor * C.TremorCamera, os.clock() * 37
		cam.CFrame *= CFrame.new(math.noise(t, 0) * f * 0.5, math.noise(0, t) * f * 0.5, 0) * CFrame.Angles(0, 0, math.noise(t, t) * f * 0.03)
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
	texto.Text = ""
	fimCamera()
end)

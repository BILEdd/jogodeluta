-- ReplicatedStorage > GolpeExtensor > Efeitos (ModuleScript, só usado no cliente)
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local C = require(script.Parent.Config)

local pasta = Instance.new("Folder")
pasta.Name = "VFX_Extensor"
pasta.Parent = workspace

local rng = Random.new()
local E = { Pasta = pasta }

local function parte(cor, tamanho, cf, transp, forma)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Material = Enum.Material.Neon
	p.Color, p.Size, p.CFrame, p.Transparency = cor, tamanho, cf, transp or 0
	if forma == "bola" then p.Shape = Enum.PartType.Ball end
	p.Parent = pasta
	return p
end

local function animar(obj, dur, props, estilo)
	TweenService:Create(obj, TweenInfo.new(dur, estilo or Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props):Play()
end

local function sumir(p, dur, props)
	props.Transparency = 1
	animar(p, dur, props)
	Debris:AddItem(p, dur + 0.05)
end

function E.som(nome, em, pitch)
	local id = C.Sons[nome]
	if not id or id == "" then return end
	local s = Instance.new("Sound")
	s.SoundId, s.PlaybackSpeed, s.Volume, s.Parent = id, pitch or 1, 1, em
	s:Play()
	Debris:AddItem(s, 5)
end

-- Anel feito de segmentos (sem precisar de malhas)
local function criarAnel(n, cor, esp)
	local segs = {}
	for i = 1, n do segs[i] = parte(cor, Vector3.new(esp, esp, 1), CFrame.identity, 0.2) end
	return segs
end

local function moverAnel(segs, cf, raio, transp, esp)
	local n = #segs
	local comp = 2 * math.pi * raio / n * 0.8
	for i, s in segs do
		local a = i / n * math.pi * 2
		s.CFrame = cf * CFrame.new(math.cos(a) * raio, math.sin(a) * raio, 0) * CFrame.Angles(0, 0, a) * CFrame.Angles(math.pi/2, 0, 0)
		s.Size = Vector3.new(esp, esp, comp)
		s.Transparency = transp
	end
end

function E.ondaDeChoque(cf, raioFinal, dur, cor, esp)
	local segs = criarAnel(28, cor, esp)
	local t0 = os.clock()
	task.spawn(function()
		while true do
			local a = math.min((os.clock() - t0) / dur, 1)
			local s = 1 - (1 - a)^4
			moverAnel(segs, cf, 0.5 + raioFinal * s, a, esp * (1 - a) + 0.02)
			if a >= 1 then break end
			task.wait()
		end
		for _, p in segs do p:Destroy() end
	end)
end

local function raio(a, b, cor, esp, vida)
	local ant = a
	for i = 1, 4 do
		local alvo = a:Lerp(b, i / 4)
		if i < 4 then alvo += rng:NextUnitVector() * (a - b).Magnitude * 0.22 end
		local meio = (ant + alvo) / 2
		local seg = parte(cor, Vector3.new(esp, esp, (alvo - ant).Magnitude), CFrame.lookAt(meio, alvo))
		sumir(seg, vida, { Size = Vector3.new(0.01, 0.01, seg.Size.Z) })
		ant = alvo
	end
end

local function chao(pos, ignorar)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { pasta, ignorar }
	return workspace:Raycast(pos, Vector3.new(0, -12, 0), params)
end

local function pedras(pos, n, forca, personagem)
	local hit = chao(pos, personagem)
	if not hit then return end
	for _ = 1, n do
		local ang = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(1.5, forca)
		local ini = hit.Position + Vector3.new(math.cos(ang) * r, 0, math.sin(ang) * r)
		local tam = rng:NextNumber(0.25, 0.9)
		local p = parte(hit.Instance.Color, Vector3.one * tam, CFrame.new(ini))
		p.Material = hit.Material ~= Enum.Material.Air and hit.Material or Enum.Material.Rock
		sumir(p, rng:NextNumber(0.45, 0.9), {
			CFrame = CFrame.new(ini + Vector3.new(math.cos(ang), rng:NextNumber(1, 3), math.sin(ang)) * (forca * 0.35))
				* CFrame.Angles(rng:NextNumber(-3,3), rng:NextNumber(-3,3), rng:NextNumber(-3,3)) })
	end
end

local function destaque(modelo, dur, cor)
	local h = Instance.new("Highlight")
	h.FillColor, h.OutlineColor, h.FillTransparency = cor, C.CorNucleo, 0.35
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Parent = modelo
	animar(h, dur, { FillTransparency = 1, OutlineTransparency = 1 })
	Debris:AddItem(h, dur)
end

local function mao(personagem)
	return personagem:FindFirstChild("RightHand") or personagem:FindFirstChild("Right Arm")
end
local function posPunho(m)
	if m.Name == "Right Arm" then return (m.CFrame * CFrame.new(0, -1, 0)).Position end
	return m.Position
end

-- CARGA: devolve um controlador { atualizar(k, noMaximo, dt), maximo(), destruir() }
function E.criarCarga(personagem)
	local m = mao(personagem)
	local hrp = personagem:FindFirstChild("HumanoidRootPart")
	if not m or not hrp then return nil end

	local nucleo = parte(C.CorNucleo, Vector3.one * 0.3, m.CFrame, 0, "bola")
	local halo = parte(C.Cor, Vector3.one, m.CFrame, 0.55, "bola")
	local casca = parte(C.Cor, Vector3.one * 2, m.CFrame, 0, "bola")
	casca.Material = Enum.Material.ForceField
	local luz = Instance.new("PointLight")
	luz.Color, luz.Parent = C.Cor, nucleo
	local faiscas = Instance.new("ParticleEmitter")
	faiscas.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	faiscas.Color = ColorSequence.new(C.CorNucleo, C.Cor)
	faiscas.LightEmission, faiscas.Lifetime = 1, NumberRange.new(0.2, 0.45)
	faiscas.Speed, faiscas.SpreadAngle = NumberRange.new(3, 9), Vector2.new(180, 180)
	faiscas.Size = NumberSequence.new(0.45, 0)
	faiscas.Parent = nucleo
	local a1, a2 = criarAnel(16, C.Cor, 0.09), criarAnel(12, C.CorExtra, 0.07)
	E.som("Carga", hrp)

	local giro, acArco, acSuga, acChao = 0, 0, 0, 0
	local ctl = {}
	function ctl.atualizar(k, noMaximo, dt)
		if not m.Parent then return end
		local p = posPunho(m)
		local pulso = 1 + math.sin(os.clock() * (18 + 30 * k)) * (noMaximo and 0.18 or 0.07)
		nucleo.CFrame, halo.CFrame, casca.CFrame = CFrame.new(p), CFrame.new(p), CFrame.new(p)
		nucleo.Size = Vector3.one * (0.3 + 1.1 * k) * pulso
		halo.Size = Vector3.one * (0.7 + 2 * k) * pulso
		casca.Size = Vector3.one * (1.2 + 2.6 * k)
		luz.Range, luz.Brightness = 6 + 14 * k, 1 + 4 * k
		faiscas.Rate = 15 + 110 * k
		giro += dt * (5 + 18 * k)
		local base = CFrame.lookAt(p, p + hrp.CFrame.LookVector)
		moverAnel(a1, base * CFrame.Angles(0.5, 0, giro), 1 + k * 0.8, 0.7 - 0.6 * k, 0.05 + 0.08 * k)
		moverAnel(a2, base * CFrame.Angles(0, giro * 0.7, 1.2), 0.8 + k * 1.3, 0.8 - 0.6 * k, 0.04 + 0.06 * k)

		acSuga += dt
		if not noMaximo and acSuga > 0.045 - 0.025 * k then
			acSuga = 0
			local origem = p + rng:NextUnitVector() * rng:NextNumber(4, 8)
			local f = parte(rng:NextNumber() < 0.25 and C.CorExtra or C.Cor,
				Vector3.new(0.12, 0.12, 2), CFrame.lookAt(origem, p), 0.2)
			animar(f, 0.2, { CFrame = CFrame.lookAt(p, p + (p - origem)), Size = Vector3.new(0.03, 0.03, 0.4) },
				Enum.EasingStyle.Quad)
			Debris:AddItem(f, 0.21)
		end
		acArco += dt
		if k > 0.3 and acArco > 0.09 - 0.05 * k then
			acArco = 0
			raio(p, p + rng:NextUnitVector() * (1 + 2.5 * k), C.CorNucleo, 0.05 + 0.08 * k, 0.09)
		end
		acChao += dt
		if acChao > 0.28 - 0.16 * k then
			acChao = 0
			local hit = chao(hrp.Position, personagem)
			if hit then
				E.ondaDeChoque(CFrame.new(hit.Position + Vector3.new(0, 0.15, 0)) * CFrame.Angles(math.pi/2, 0, 0),
					3 + 4 * k, 0.35, C.Cor, 0.12)
				pedras(hrp.Position, 2, 4, personagem)
			end
		end
	end
	function ctl.maximo()
		local p = posPunho(m)
		destaque(personagem, 0.6, C.Cor)
		E.ondaDeChoque(CFrame.lookAt(p, p + hrp.CFrame.LookVector), 6, 0.25, C.CorNucleo, 0.3)
		for _ = 1, 8 do raio(p, p + rng:NextUnitVector() * 5, C.CorExtra, 0.18, 0.18) end
		sumir(parte(C.CorNucleo, Vector3.one, CFrame.new(p), 0.1, "bola"), 0.2, { Size = Vector3.one * 7 })
		pedras(hrp.Position, 14, 7, personagem)
		E.som("Maximo", hrp)
	end
	function ctl.destruir()
		for _, p in { nucleo, halo, casca } do p:Destroy() end
		for _, p in a1 do p:Destroy() end
		for _, p in a2 do p:Destroy() end
	end
	return ctl
end

local function imagemResidual(personagem)
	for _, p in personagem:GetChildren() do
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
			local tam = p.Name == "Head" and Vector3.one * 1.15 or p.Size
			sumir(parte(C.Cor, tam, p.CFrame, 0.55), 0.22, { Size = tam * 0.8 })
		end
	end
end

function E.investida(personagem, dir, dur)
	local hrp = personagem:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	E.som("Soco", hrp)
	destaque(personagem, dur + 0.15, C.CorNucleo)
	local ini = hrp.Position
	E.ondaDeChoque(CFrame.lookAt(ini, ini + dir), 9, 0.3, C.CorNucleo, 0.45)
	E.ondaDeChoque(CFrame.lookAt(ini - dir, ini), 6, 0.35, C.CorExtra, 0.25)
	pedras(ini, 16, 6, personagem)
	task.spawn(function()
		local t0, ant, ultimaImg = os.clock(), ini, 0
		while os.clock() - t0 < dur and hrp.Parent do
			local m = mao(personagem)
			if os.clock() - ultimaImg > 0.035 then ultimaImg = os.clock(); imagemResidual(personagem) end
			if m then
				local p = posPunho(m)
				sumir(parte(C.CorNucleo, Vector3.one * 2.2, CFrame.new(p), 0, "bola"), 0.2, { Size = Vector3.one * 0.2 })
				sumir(parte(C.Cor, Vector3.one * 3.4, CFrame.new(p), 0.5, "bola"), 0.25, { Size = Vector3.one * 0.5 })
			end
			for _ = 1, 4 do
				local off = hrp.CFrame.RightVector * rng:NextNumber(-4, 4) + Vector3.yAxis * rng:NextNumber(-2.5, 3)
				local c = hrp.Position + off
				sumir(parte(C.CorNucleo, Vector3.new(0.07, 0.07, rng:NextNumber(4, 10)), CFrame.lookAt(c, c + dir), 0.3),
					0.16, { CFrame = CFrame.lookAt(c - dir * 6, c) })
			end
			if (hrp.Position - ant).Magnitude > 4 then
				E.ondaDeChoque(CFrame.lookAt(hrp.Position, hrp.Position + dir), 4.5, 0.25, C.Cor, 0.18)
				ant = hrp.Position
			end
			task.wait()
		end
	end)
end

local function clarao(intensidade)
	if not C.Flashes then return end
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Brightness, cc.Contrast, cc.Saturation = 0.3 * intensidade, 0.45 * intensidade, -0.6 * intensidade
	cc.TintColor = Color3.fromRGB(215, 230, 255)
	cc.Parent = Lighting
	animar(cc, 0.3, { Brightness = 0, Contrast = 0, Saturation = 0, TintColor = Color3.new(1, 1, 1) })
	Debris:AddItem(cc, 0.32)
end

function E.impacto(pos, dir, personagem, participante)
	local cf = CFrame.lookAt(pos, pos + dir)
	if participante then clarao(1) end
	sumir(parte(C.CorNucleo, Vector3.one * 2, cf, 0, "bola"), 0.22, { Size = Vector3.one * 11 })
	sumir(parte(C.Cor, Vector3.one * 3, cf, 0.35, "bola"), 0.38, { Size = Vector3.one * 17 })
	-- brilho horizontal tipo lente
	sumir(parte(C.Cor, Vector3.new(2, 0.5, 0.5), CFrame.new(pos) * (workspace.CurrentCamera.CFrame.Rotation), 0.1),
		0.3, { Size = Vector3.new(34, 0.05, 0.05) })
	for i = 1, 3 do
		E.ondaDeChoque(cf * CFrame.new(0, 0, -(i - 1) * 2.5), 14 - i * 3, 0.25 + i * 0.09, i == 2 and C.CorExtra or C.CorNucleo, 0.6 - i * 0.12)
	end
	for _ = 1, 30 do
		local d = (dir * 1.6 + rng:NextUnitVector()).Unit
		local comp = rng:NextNumber(3, 9)
		local s = parte(rng:NextNumber() < 0.3 and C.CorExtra or C.CorNucleo,
			Vector3.new(0.35, 0.35, comp), CFrame.lookAt(pos + d * 2, pos + d * 3))
		local fim = pos + d * rng:NextNumber(9, 18)
		sumir(s, rng:NextNumber(0.18, 0.34), { CFrame = CFrame.lookAt(fim, fim + d), Size = Vector3.new(0.02, 0.02, comp * 0.4) })
	end
	for _ = 1, 10 do raio(pos, pos + rng:NextUnitVector() * 8, C.Cor, 0.22, 0.2) end
	pedras(pos, 26, 9, personagem)
	local ancora = parte(C.Cor, Vector3.one, cf, 1)
	E.som("Impacto", ancora)
	Debris:AddItem(ancora, 4)
end

function E.quique(pos, normal)
	local cf = CFrame.lookAt(pos, pos + normal)
	E.ondaDeChoque(cf, 10, 0.4, C.CorNucleo, 0.5)
	E.ondaDeChoque(cf, 6, 0.3, C.CorExtra, 0.3)
	for _ = 1, 12 do raio(pos, pos + (normal + rng:NextUnitVector()).Unit * 7, C.Cor, 0.18, 0.2) end
end

return E

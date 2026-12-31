-- ReplicatedStorage > GolpeExtensor > Efeitos (ModuleScript, só usado no cliente)
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local C = require(script.Parent.Config)

local pasta = Instance.new("Folder")
pasta.Name = "VFX_Contra"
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

local NATIVOS = {
	Postura = { "action_get_up.mp3", 1.7 }, Esquiva = { "action_jump.mp3", 1.6 },
	Impacto = { "action_jump_land.mp3", 0.65 }, Queda = { "action_jump_land.mp3", 0.5 },
}
function E.som(nome, em, pitch)
	local id, vel = C.Sons[nome], pitch or 1
	if not id or id == "" then
		local n = NATIVOS[nome]
		if not n then return end
		id, vel = "rbxasset://sounds/" .. n[1], vel * n[2]
	end
	local s = Instance.new("Sound")
	s.SoundId, s.PlaybackSpeed, s.Volume = id, vel * rng:NextNumber(0.94, 1.06), 1
	s.RollOffMaxDistance = 90
	s.Parent = em
	s:Play()
	Debris:AddItem(s, 4)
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

function E.ondaDeChoque(cf, _raioFinal, _dur, _cor, _esp)
	local pos = if typeof(cf) == "CFrame" then cf.Position else cf
	local holder = parte(C.Cor, Vector3.one * 0.08, CFrame.new(pos), 1)
	holder.Material = Enum.Material.SmoothPlastic
	local dust = Instance.new("ParticleEmitter")
	dust.Texture = textura("Dirt")
	dust.Color = ColorSequence.new(Color3.fromRGB(168, 154, 132), Color3.fromRGB(112, 106, 98))
	dust.Size = NumberSequence.new(0.24, 0.46)
	dust.Transparency = NumberSequence.new(0.42, 1)
	dust.Lifetime = NumberRange.new(0.14, 0.22)
	dust.Speed = NumberRange.new(1.2, 2.8)
	dust.SpreadAngle = Vector2.new(46, 10)
	dust.EmissionDirection = Enum.NormalId.Top
	dust.Rate = 0
	dust.Parent = holder
	dust:Emit(3)
	Debris:AddItem(holder, 0.32)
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

local function textura(kind)
	local ok, EffectsConfig = pcall(function()
		return require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("EffectsConfig"))
	end)
	if ok and EffectsConfig and EffectsConfig.texture then
		return EffectsConfig.texture(kind)
	end
	return "rbxasset://textures/particles/sparkles_main.dds"
end

local function claraoContato(holder, peso)
	local gui = Instance.new("BillboardGui")
	gui.Name = "ContraContato"
	gui.AlwaysOnTop = false
	gui.LightInfluence = 0
	gui.Size = UDim2.fromScale(1.08 * peso, 1.08 * peso)
	gui.Parent = holder
	local img = Instance.new("ImageLabel")
	img.BackgroundTransparency = 1
	img.Size = UDim2.fromScale(1, 1)
	img.Image = textura("Flare")
	img.ImageColor3 = C.CorNucleo
	img.ImageTransparency = 0.03
	img.Parent = gui
	local arco = Instance.new("ImageLabel")
	arco.BackgroundTransparency = 1
	arco.AnchorPoint = Vector2.new(0.5, 0.5)
	arco.Position = UDim2.fromScale(0.5, 0.5)
	arco.Size = UDim2.fromScale(0.5, 0.5)
	arco.Image = textura("Twirl")
	arco.ImageColor3 = C.Cor
	arco.ImageTransparency = 0.2
	arco.Parent = gui
	task.delay(0.045, function()
		if img.Parent then animar(img, 0.07, { ImageTransparency = 1 }) end
		if arco.Parent then animar(arco, 0.08, { ImageTransparency = 1 }) end
	end)
	Debris:AddItem(gui, 0.15)
end

local function apagarBeam(beam, vida)
	local t0 = os.clock()
	task.spawn(function()
		while beam.Parent and os.clock() - t0 < vida do
			local a = (os.clock() - t0) / vida
			beam.Transparency = NumberSequence.new(0.08 + a * 0.92)
			task.wait()
		end
		if beam.Parent then beam:Destroy() end
	end)
end

local function choqueDeSoco(pos, dir)
	local look = dir.Magnitude > 0.05 and dir.Unit or Vector3.new(0, 0, -1)
	local cf = CFrame.lookAt(pos, pos + look)
	local flash = parte(C.CorNucleo, Vector3.one * 0.14, cf, 1)
	flash.Material = Enum.Material.SmoothPlastic
	claraoContato(flash, 1.05)
	local luz = Instance.new("PointLight")
	luz.Color, luz.Brightness, luz.Range, luz.Parent = C.CorNucleo, 1.7, 6, flash
	animar(luz, 0.08, { Brightness = 0 })
	Debris:AddItem(flash, 0.15)

	local marca = parte(C.Cor, Vector3.one * 0.06, cf, 1)
	local crescente = Instance.new("ParticleEmitter")
	crescente.Texture = textura("Slash")
	crescente.Color = ColorSequence.new(C.CorNucleo, C.Cor)
	crescente.Size = NumberSequence.new(1.5, 0.8)
	crescente.Transparency = NumberSequence.new(0.05, 1)
	crescente.Lifetime = NumberRange.new(0.11, 0.13)
	crescente.Speed = NumberRange.new(0.4, 0.8)
	crescente.SpreadAngle = Vector2.new(4, 6)
	crescente.EmissionDirection = Enum.NormalId.Front
	crescente.Orientation = Enum.ParticleOrientation.VelocityParallel
	crescente.Rotation = NumberRange.new(0, 12)
	crescente.LightEmission = 0.75
	crescente.Rate = 0
	crescente.Parent = marca
	crescente:Emit(2)
	Debris:AddItem(marca, 0.22)

	local de = parte(C.Cor, Vector3.one * 0.06, cf, 1)
	local ate = parte(C.Cor, Vector3.one * 0.06, cf * CFrame.new(0, 0, -1.9), 1)
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Parent, a1.Parent = de, ate
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = a0, a1
	beam.Texture = textura("Flare")
	beam.TextureMode = Enum.TextureMode.Stretch
	beam.Color = ColorSequence.new(C.CorNucleo, C.Cor)
	beam.Transparency = NumberSequence.new(0.06)
	beam.Width0, beam.Width1 = 0.38, 0.08
	beam.FaceCamera = true
	beam.LightEmission = 0.8
	beam.Parent = de
	apagarBeam(beam, 0.11)
	Debris:AddItem(de, 0.16)
	Debris:AddItem(ate, 0.16)

	local holder = parte(C.Cor, Vector3.one * 0.08, cf, 1)
	local em = Instance.new("ParticleEmitter")
	em.Texture = textura("Spark")
	em.Color = ColorSequence.new(C.CorNucleo, C.Cor)
	em.Size = NumberSequence.new(0.18, 0.03)
	em.Transparency = NumberSequence.new(0.05, 1)
	em.Lifetime = NumberRange.new(0.08, 0.14)
	em.Speed = NumberRange.new(9, 15)
	em.SpreadAngle = Vector2.new(12, 16)
	em.EmissionDirection = Enum.NormalId.Front
	em.Orientation = Enum.ParticleOrientation.VelocityParallel
	em.LightEmission = 0.8
	em.Rate = 0
	em.Parent = holder
	em:Emit(5)
	local corte = Instance.new("ParticleEmitter")
	corte.Texture = textura("Slash")
	corte.Color = ColorSequence.new(C.CorNucleo, C.CorExtra)
	corte.Size = NumberSequence.new(0.3, 0.06)
	corte.Transparency = NumberSequence.new(0.1, 1)
	corte.Lifetime = NumberRange.new(0.08, 0.12)
	corte.Speed = NumberRange.new(7, 12)
	corte.SpreadAngle = Vector2.new(10, 14)
	corte.EmissionDirection = Enum.NormalId.Front
	corte.Orientation = Enum.ParticleOrientation.VelocityParallel
	corte.LightEmission = 0.7
	corte.Rate = 0
	corte.Parent = holder
	corte:Emit(2)
	Debris:AddItem(holder, 0.26)

	local chao = parte(C.Cor, Vector3.one * 0.06, CFrame.new(pos.X, pos.Y - 2.15, pos.Z), 1)
	local dust = Instance.new("ParticleEmitter")
	dust.Texture = textura("Dirt")
	dust.Color = ColorSequence.new(Color3.fromRGB(168, 154, 132), Color3.fromRGB(112, 106, 98))
	dust.Size = NumberSequence.new(0.26, 0.48)
	dust.Transparency = NumberSequence.new(0.42, 1)
	dust.Lifetime = NumberRange.new(0.16, 0.24)
	dust.Speed = NumberRange.new(1.4, 3.2)
	dust.SpreadAngle = Vector2.new(48, 10)
	dust.EmissionDirection = Enum.NormalId.Top
	dust.Rate = 0
	dust.Parent = chao
	dust:Emit(4)
	Debris:AddItem(chao, 0.36)
end

function E.impacto(pos, dir, personagem, participante)
	local cf = CFrame.lookAt(pos, pos + dir)
	choqueDeSoco(pos, dir)
	local ancora = parte(C.Cor, Vector3.one, cf, 1)
	E.som("Impacto", ancora)
	Debris:AddItem(ancora, 4)
end

function E.quique(pos, normal)
	local look = (normal and normal.Magnitude > 0.05) and normal.Unit or Vector3.yAxis
	local cf = CFrame.lookAt(pos, pos + look)
	local holder = parte(C.CorNucleo, Vector3.one * 0.1, cf, 1)
	claraoContato(holder, 0.82)
	local marca = parte(C.Cor, Vector3.one * 0.06, cf, 1)
	local crescente = Instance.new("ParticleEmitter")
	crescente.Texture = textura("Slash")
	crescente.Color = ColorSequence.new(C.CorNucleo, C.Cor)
	crescente.Size = NumberSequence.new(1.05, 0.5)
	crescente.Transparency = NumberSequence.new(0.08, 1)
	crescente.Lifetime = NumberRange.new(0.1, 0.12)
	crescente.Speed = NumberRange.new(0.3, 0.6)
	crescente.EmissionDirection = Enum.NormalId.Front
	crescente.Orientation = Enum.ParticleOrientation.VelocityParallel
	crescente.LightEmission = 0.7
	crescente.Rate = 0
	crescente.Parent = marca
	crescente:Emit(1)
	Debris:AddItem(holder, 0.16)
	Debris:AddItem(marca, 0.2)
end

-- ===== Extras do Ender =====
-- rastro curvo do punho: garante que o golpe "chega" visualmente no ponto atingido
function E.rastro(de, ate, cfBase, lado, forca)
	local ctrl = de:Lerp(ate, 0.5) + cfBase.RightVector * lado[1] * 0.45 + Vector3.yAxis * lado[2] * 0.45
	local ant = de
	for i = 1, 6 do
		local a = i / 6
		local p = de:Lerp(ctrl, a):Lerp(ctrl:Lerp(ate, a), a)
		if (p - ant).Magnitude > 0.05 then
			local holder = parte(C.CorNucleo, Vector3.one * 0.05, CFrame.lookAt((p + ant) / 2, p), 1)
			holder.Material = Enum.Material.SmoothPlastic
			local risco = Instance.new("ParticleEmitter")
			risco.Texture = textura("Slash")
			risco.Color = ColorSequence.new(C.CorNucleo, C.Cor)
			risco.Size = NumberSequence.new(0.22 + a * 0.12, 0.04)
			risco.Transparency = NumberSequence.new(0.12, 1)
			risco.Lifetime = NumberRange.new(0.08, 0.12)
			risco.Speed = NumberRange.new(0.2, 0.5)
			risco.EmissionDirection = Enum.NormalId.Front
			risco.Orientation = Enum.ParticleOrientation.VelocityParallel
			risco.LightEmission = 0.65
			risco.Rate = 0
			risco.Parent = holder
			risco:Emit(1)
			Debris:AddItem(holder, 0.2)
		end
		ant = p
	end
	local fim = parte(C.Cor, Vector3.one * 0.06, CFrame.lookAt(ate, ate + (ate - de)), 1)
	fim.Material = Enum.Material.SmoothPlastic
	local clarao = Instance.new("ParticleEmitter")
	clarao.Texture = textura("Flare")
	clarao.Color = ColorSequence.new(C.CorNucleo, C.Cor)
	clarao.Size = NumberSequence.new(0.45, 0.08)
	clarao.Transparency = NumberSequence.new(0.1, 1)
	clarao.Lifetime = NumberRange.new(0.08, 0.12)
	clarao.Speed = NumberRange.new(0, 0.2)
	clarao.LightEmission = 0.8
	clarao.Rate = 0
	clarao.Parent = fim
	clarao:Emit(1)
	Debris:AddItem(fim, 0.18)
end

function E.golpe(pos, dir, forca, participante)
	choqueDeSoco(pos, dir)
	local _ = forca
	local _p = participante
end

-- ativação: escurece a tela, pincéladas de energia subindo e anéis
function E.ativar(personagem, dur, participante)
	local hrp = personagem:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	destaque(personagem, dur + 0.4, C.Cor)
	E.som("Carga", hrp)
	if participante then
		local cc = Instance.new("ColorCorrectionEffect")
		cc.Parent = Lighting
		animar(cc, 0.1, { Brightness = -0.35, Saturation = -0.5, TintColor = Color3.fromRGB(175, 145, 255) })
		task.delay(dur, function()
			animar(cc, 0.3, { Brightness = 0, Saturation = 0, TintColor = Color3.new(1, 1, 1) })
			Debris:AddItem(cc, 0.32)
		end)
	end
	local chaoPos = hrp.Position - Vector3.new(0, 2.8, 0)
	for i = 0, 2 do
		task.delay(i * dur / 3, E.ondaDeChoque, CFrame.new(chaoPos) * CFrame.Angles(math.pi / 2, 0, 0), 8, 0.35, C.Cor, 0.35)
	end
	task.spawn(function()
		local t0 = os.clock()
		while os.clock() - t0 < dur do
			for _ = 1, 3 do
				local a = rng:NextNumber(0, math.pi * 2)
				local p = chaoPos + Vector3.new(math.cos(a), 0, math.sin(a)) * rng:NextNumber(1.5, 4.5)
				local s = parte(rng:NextNumber() < 0.5 and C.Cor or C.CorExtra, Vector3.new(0.3, 2.5, 0.08),
					CFrame.new(p) * CFrame.Angles(0, -a, rng:NextNumber(-0.4, 0.4)), 0.2)
				sumir(s, 0.3, { CFrame = s.CFrame + Vector3.new(0, 5, 0), Size = Vector3.new(0.02, 5, 0.02) })
			end
			raio(hrp.Position, hrp.Position + rng:NextUnitVector() * 4, C.CorExtra, 0.1, 0.1)
			task.wait(0.03)
		end
	end)
end

return E

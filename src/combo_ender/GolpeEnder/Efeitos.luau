-- ReplicatedStorage > GolpeEnder > Efeitos (ModuleScript, só usado no cliente)
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = require(script.Parent.Config)
local EffectsConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("EffectsConfig"))

local pasta = Instance.new("Folder")
pasta.Name = "VFX_Ender"
pasta.Parent = workspace

local rng = Random.new()
local E = { Pasta = pasta }

local function parte(cor, tamanho, cf, transp, forma)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Material = Enum.Material.SmoothPlastic
	p.Color, p.Size, p.CFrame, p.Transparency = cor, tamanho, cf, transp or 0
	if forma == "bola" then p.Shape = Enum.PartType.Ball end
	p.Parent = pasta
	return p
end

local function animar(obj, dur, props, estilo)
	TweenService:Create(obj, TweenInfo.new(dur, estilo or Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props):Play()
end

function E.som(nome, em, pitch)
	local id = C.Sons[nome]
	if not id or id == "" then return end
	local s = Instance.new("Sound")
	s.SoundId, s.PlaybackSpeed, s.Volume, s.Parent = id, pitch or 1, 1, em
	s:Play()
	Debris:AddItem(s, 5)
end

local function olhar(dir)
	if dir and dir.Magnitude > 0.05 then
		return dir.Unit
	end
	return Vector3.new(0, 0, -1)
end

local function destaque(modelo, dur, cor)
	local h = Instance.new("Highlight")
	h.FillColor, h.OutlineColor, h.FillTransparency, h.OutlineTransparency = cor, C.CorNucleo, 0.84, 0.42
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Parent = modelo
	animar(h, dur, { FillTransparency = 1, OutlineTransparency = 1 })
	Debris:AddItem(h, dur)
end

local function claraoContato(holder, peso)
	local gui = Instance.new("BillboardGui")
	gui.Name = "EnderContato"
	gui.AlwaysOnTop = false
	gui.LightInfluence = 0
	gui.Size = UDim2.fromScale(1.08 * peso, 1.08 * peso)
	gui.Parent = holder
	local img = Instance.new("ImageLabel")
	img.BackgroundTransparency = 1
	img.Size = UDim2.fromScale(1, 1)
	img.Image = EffectsConfig.texture("Flare")
	img.ImageColor3 = C.CorNucleo
	img.ImageTransparency = 0.03
	img.Parent = gui
	local arco = Instance.new("ImageLabel")
	arco.BackgroundTransparency = 1
	arco.AnchorPoint = Vector2.new(0.5, 0.5)
	arco.Position = UDim2.fromScale(0.5, 0.5)
	arco.Size = UDim2.fromScale(0.5, 0.5)
	arco.Image = EffectsConfig.texture("Twirl")
	arco.ImageColor3 = C.Cor
	arco.ImageTransparency = 0.18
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

local function beamDirecao(cf, alcance, largura, vida)
	local de = parte(C.Cor, Vector3.one * 0.06, cf, 1)
	local ate = parte(C.Cor, Vector3.one * 0.06, cf * CFrame.new(0, 0, -alcance), 1)
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Parent, a1.Parent = de, ate
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = a0, a1
	beam.Texture = EffectsConfig.texture("Flare")
	beam.TextureMode = Enum.TextureMode.Stretch
	beam.Color = ColorSequence.new(C.CorNucleo, C.Cor)
	beam.Transparency = NumberSequence.new(0.06)
	beam.Width0, beam.Width1 = largura, largura * 0.16
	beam.FaceCamera = true
	beam.LightEmission = 0.85
	beam.Parent = de
	apagarBeam(beam, vida)
	Debris:AddItem(de, vida + 0.04)
	Debris:AddItem(ate, vida + 0.04)
end

local function marcaCrescente(cf, tamanho, vida)
	local holder = parte(C.Cor, Vector3.one * 0.06, cf, 1)
	local marca = Instance.new("ParticleEmitter")
	marca.Texture = EffectsConfig.texture("Slash")
	marca.Color = ColorSequence.new(C.CorNucleo, C.Cor)
	marca.Size = NumberSequence.new(tamanho, tamanho * 0.55)
	marca.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.04),
		NumberSequenceKeypoint.new(0.55, 0.3),
		NumberSequenceKeypoint.new(1, 1),
	})
	marca.Lifetime = NumberRange.new(vida * 0.85, vida)
	marca.Speed = NumberRange.new(0.4, 0.8)
	marca.SpreadAngle = Vector2.new(4, 6)
	marca.EmissionDirection = Enum.NormalId.Front
	marca.Orientation = Enum.ParticleOrientation.VelocityParallel
	marca.Rotation = NumberRange.new(80, 100)
	marca.LightEmission = 0.75
	marca.LightInfluence = 0
	marca.Rate = 0
	marca.Parent = holder
	marca:Emit(2)
	Debris:AddItem(holder, vida + 0.08)
end

local function faiscasFrente(cf, peso, n)
	local holder = parte(C.Cor, Vector3.one * 0.08, cf, 1)
	local em = Instance.new("ParticleEmitter")
	em.Texture = EffectsConfig.texture("Spark")
	em.Color = ColorSequence.new(C.CorNucleo, C.Cor)
	em.Size = NumberSequence.new(0.2 * peso, 0.03)
	em.Transparency = NumberSequence.new(0.04, 1)
	em.Lifetime = NumberRange.new(0.08, 0.15)
	em.Speed = NumberRange.new(10 * peso, 17 * peso)
	em.SpreadAngle = Vector2.new(12, 16)
	em.EmissionDirection = Enum.NormalId.Front
	em.Orientation = Enum.ParticleOrientation.VelocityParallel
	em.LightEmission = 0.85
	em.LightInfluence = 0
	em.Drag = 5
	em.Rate = 0
	em.Parent = holder
	em:Emit(n)
	local corte = Instance.new("ParticleEmitter")
	corte.Texture = EffectsConfig.texture("Slash")
	corte.Color = ColorSequence.new(C.CorNucleo, C.CorExtra)
	corte.Size = NumberSequence.new(0.32 * peso, 0.07)
	corte.Transparency = NumberSequence.new(0.08, 1)
	corte.Lifetime = NumberRange.new(0.08, 0.13)
	corte.Speed = NumberRange.new(8, 13)
	corte.SpreadAngle = Vector2.new(10, 14)
	corte.EmissionDirection = Enum.NormalId.Front
	corte.Orientation = Enum.ParticleOrientation.VelocityParallel
	corte.LightEmission = 0.7
	corte.LightInfluence = 0
	corte.Rate = 0
	corte.Parent = holder
	corte:Emit(math.max(1, math.floor(n * 0.35)))
	Debris:AddItem(holder, 0.28)
end

local function poeiraBaixa(pos)
	local holder = parte(C.Cor, Vector3.one * 0.08, CFrame.new(pos.X, pos.Y - 2.15, pos.Z), 1)
	local dust = Instance.new("ParticleEmitter")
	dust.Texture = EffectsConfig.texture("Dirt")
	dust.Color = ColorSequence.new(Color3.fromRGB(168, 154, 132), Color3.fromRGB(112, 106, 98))
	dust.Size = NumberSequence.new(0.28, 0.52)
	dust.Transparency = NumberSequence.new(0.4, 1)
	dust.Lifetime = NumberRange.new(0.16, 0.26)
	dust.Speed = NumberRange.new(1.5, 3.4)
	dust.SpreadAngle = Vector2.new(50, 10)
	dust.EmissionDirection = Enum.NormalId.Top
	dust.LightEmission = 0
	dust.Rate = 0
	dust.Parent = holder
	dust:Emit(4)
	local smoke = Instance.new("ParticleEmitter")
	smoke.Texture = EffectsConfig.texture("Smoke")
	smoke.Color = ColorSequence.new(Color3.fromRGB(112, 106, 98), Color3.fromRGB(168, 154, 132))
	smoke.Size = NumberSequence.new(0.32, 0.62)
	smoke.Transparency = NumberSequence.new(0.55, 1)
	smoke.Lifetime = NumberRange.new(0.18, 0.28)
	smoke.Speed = NumberRange.new(0.5, 1.2)
	smoke.SpreadAngle = Vector2.new(36, 8)
	smoke.EmissionDirection = Enum.NormalId.Top
	smoke.Rate = 0
	smoke.Parent = holder
	smoke:Emit(2)
	Debris:AddItem(holder, 0.4)
end

local function choqueDeSoco(pos, dir, peso, pesado)
	local look = olhar(dir)
	local cf = CFrame.lookAt(pos, pos + look)
	local flash = parte(C.CorNucleo, Vector3.one * 0.14, cf, 1)
	claraoContato(flash, math.min(peso, 1.15))
	local luz = Instance.new("PointLight")
	luz.Color, luz.Brightness, luz.Range, luz.Parent = C.CorNucleo, 1.7 * peso, 6, flash
	animar(luz, 0.08, { Brightness = 0 })
	Debris:AddItem(flash, 0.15)
	marcaCrescente(cf, (pesado and 1.7 or 1.35) * math.min(peso, 1.15), 0.13)
	beamDirecao(cf, (pesado and 2.15 or 1.55) * math.min(peso, 1.15), 0.42 * math.min(peso, 1.15), 0.11)
	faiscasFrente(cf, math.min(peso, 1.15), pesado and 7 or 5)
	if pesado then
		poeiraBaixa(pos)
	end
end

-- Mantido para o cliente. Não desenha anel: só poeira baixa no ponto.
function E.ondaDeChoque(cf, _raioFinal, _dur, _cor, _esp)
	local pos = if typeof(cf) == "CFrame" then cf.Position else cf
	poeiraBaixa(pos)
end

function E.criarCarga(personagem)
	local m = personagem:FindFirstChild("RightHand") or personagem:FindFirstChild("Right Arm")
	local hrp = personagem:FindFirstChild("HumanoidRootPart")
	if not m or not hrp then return nil end
	local nucleo = parte(C.CorNucleo, Vector3.one * 0.2, m.CFrame, 0.28, "bola")
	local brilho = Instance.new("ParticleEmitter")
	brilho.Texture = EffectsConfig.texture("Flare")
	brilho.Color = ColorSequence.new(C.Cor, C.CorNucleo)
	brilho.Size = NumberSequence.new(0.16, 0)
	brilho.Transparency = NumberSequence.new(0.15, 1)
	brilho.Lifetime = NumberRange.new(0.12, 0.2)
	brilho.Speed = NumberRange.new(0.1, 0.4)
	brilho.LightEmission = 0.8
	brilho.Rate = 8
	brilho.Parent = nucleo
	E.som("Carga", hrp)
	local ctl = {}
	function ctl.atualizar(k, _noMaximo, _dt)
		if not m.Parent then return end
		local p = if m.Name == "Right Arm" then (m.CFrame * CFrame.new(0, -1, 0)).Position else m.Position
		nucleo.CFrame = CFrame.new(p)
		nucleo.Size = Vector3.one * (0.18 + 0.2 * k)
		brilho.Rate = 6 + 8 * k
	end
	function ctl.maximo()
		brilho:Emit(5)
		E.som("Maximo", hrp)
	end
	function ctl.destruir()
		nucleo:Destroy()
	end
	return ctl
end

function E.investida(personagem, dir, dur)
	local hrp = personagem:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	E.som("Soco", hrp)
	destaque(personagem, math.min(dur + 0.08, 0.2), C.CorNucleo)
	local m = personagem:FindFirstChild("RightHand") or personagem:FindFirstChild("Right Arm")
	if m then
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Position = Vector3.new(0, 0.08, -0.24)
		a1.Position = Vector3.new(0, -0.08, 0.14)
		local trail = Instance.new("Trail")
		trail.Attachment0, trail.Attachment1 = a0, a1
		trail.Texture = EffectsConfig.texture("Slash")
		trail.TextureMode = Enum.TextureMode.Stretch
		trail.Color = ColorSequence.new(C.CorNucleo, C.Cor)
		trail.Transparency = NumberSequence.new(0.12, 1)
		trail.Lifetime = 0.1
		trail.LightEmission = 0.6
		trail.FaceCamera = true
		a0.Parent, a1.Parent, trail.Parent = m, m, m
		task.delay(dur, function()
			trail.Enabled = false
		end)
		Debris:AddItem(a0, dur + 0.2)
		Debris:AddItem(a1, dur + 0.2)
		Debris:AddItem(trail, dur + 0.2)
	end
	local _ = dir
end

function E.impacto(pos, dir, personagem, participante)
	choqueDeSoco(pos, dir, 1.15, true)
	local ancora = parte(C.Cor, Vector3.one * 0.08, CFrame.new(pos), 1)
	E.som("Impacto", ancora)
	Debris:AddItem(ancora, 4)
	local _ = personagem
	local _p = participante
end

function E.quique(pos, normal)
	local look = olhar(normal)
	local cf = CFrame.lookAt(pos, pos + look)
	local holder = parte(C.CorNucleo, Vector3.one * 0.1, cf, 1)
	claraoContato(holder, 0.82)
	Debris:AddItem(holder, 0.16)
	marcaCrescente(cf, 1.05, 0.11)
	faiscasFrente(cf, 0.85, 3)
	poeiraBaixa(pos)
end

function E.rastro(de, ate, cfBase, lado, forca)
	local ctrl = de:Lerp(ate, 0.5) + cfBase.RightVector * (lado[1] or 0) * 0.35 + Vector3.yAxis * (lado[2] or 0) * 0.35
	local ant = de
	for i = 1, 5 do
		local a = i / 5
		local p = de:Lerp(ctrl, a):Lerp(ctrl:Lerp(ate, a), a)
		if (p - ant).Magnitude > 0.05 then
			local holder = parte(C.CorNucleo, Vector3.one * 0.05, CFrame.lookAt((p + ant) / 2, p), 1)
			local risco = Instance.new("ParticleEmitter")
			risco.Texture = EffectsConfig.texture("Slash")
			risco.Color = ColorSequence.new(C.CorNucleo, C.Cor)
			risco.Size = NumberSequence.new(0.2 + a * 0.1, 0.04)
			risco.Transparency = NumberSequence.new(0.12, 1)
			risco.Lifetime = NumberRange.new(0.08, 0.12)
			risco.Speed = NumberRange.new(0.2, 0.45)
			risco.EmissionDirection = Enum.NormalId.Front
			risco.Orientation = Enum.ParticleOrientation.VelocityParallel
			risco.LightEmission = 0.65
			risco.Rate = 0
			risco.Parent = holder
			risco:Emit(1)
			Debris:AddItem(holder, 0.18)
		end
		ant = p
	end
	local _ = forca
end

function E.golpe(pos, dir, forca, participante)
	local peso = 0.85 + math.clamp(forca or 1, 1, 4) * 0.08
	choqueDeSoco(pos, dir, peso, (forca or 1) >= 3)
	E.som("Soco", workspace.Terrain, 1.3 - (forca or 1) * 0.12)
	local _ = participante
end

function E.ativar(personagem, dur, participante)
	local hrp = personagem:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	destaque(personagem, math.min(dur, 0.28), C.Cor)
	E.som("Carga", hrp)
	local holder = parte(C.Cor, Vector3.one * 0.08, hrp.CFrame, 1)
	local em = Instance.new("ParticleEmitter")
	em.Texture = EffectsConfig.texture("Flare")
	em.Color = ColorSequence.new(C.CorNucleo, C.Cor)
	em.Size = NumberSequence.new(0.22, 0.04)
	em.Transparency = NumberSequence.new(0.12, 1)
	em.Lifetime = NumberRange.new(0.1, 0.16)
	em.Speed = NumberRange.new(0.3, 0.8)
	em.SpreadAngle = Vector2.new(180, 180)
	em.LightEmission = 0.75
	em.Rate = 0
	em.Parent = holder
	em:Emit(5)
	local giro = Instance.new("ParticleEmitter")
	giro.Texture = EffectsConfig.texture("Twirl")
	giro.Color = ColorSequence.new(C.Cor, C.CorExtra)
	giro.Size = NumberSequence.new(0.4, 0.1)
	giro.Transparency = NumberSequence.new(0.25, 1)
	giro.Lifetime = NumberRange.new(0.14, 0.2)
	giro.Speed = NumberRange.new(0.1, 0.3)
	giro.RotSpeed = NumberRange.new(-80, 80)
	giro.LightEmission = 0.65
	giro.Rate = 0
	giro.Parent = holder
	giro:Emit(2)
	Debris:AddItem(holder, 0.3)
	local _ = participante
end

return E

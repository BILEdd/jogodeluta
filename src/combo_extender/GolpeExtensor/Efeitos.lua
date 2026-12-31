-- ReplicatedStorage > GolpeExtensor > Efeitos (ModuleScript, só usado no cliente)
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = require(script.Parent.Config)
local EffectsConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("EffectsConfig"))

local pasta = Instance.new("Folder")
pasta.Name = "VFX_Extensor"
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

local function destaque(modelo, dur, cor)
	local h = Instance.new("Highlight")
	h.FillColor, h.OutlineColor, h.FillTransparency, h.OutlineTransparency = cor, C.CorNucleo, 0.82, 0.4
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

local function olhar(dir)
	if dir and dir.Magnitude > 0.05 then
		return dir.Unit
	end
	return Vector3.new(0, 0, -1)
end

local function claraoContato(holder, peso)
	local gui = Instance.new("BillboardGui")
	gui.Name = "ExtensorContato"
	gui.AlwaysOnTop = false
	gui.LightInfluence = 0
	gui.Size = UDim2.fromScale(1.1 * peso, 1.1 * peso)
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
	arco.Size = UDim2.fromScale(0.52, 0.52)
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
	em.Drag = 5
	em.Rate = 0
	em.Parent = holder
	em:Emit(n)
	local corte = Instance.new("ParticleEmitter")
	corte.Texture = EffectsConfig.texture("Slash")
	corte.Color = ColorSequence.new(C.CorNucleo, C.CorExtra)
	corte.Size = NumberSequence.new(0.34 * peso, 0.08)
	corte.Transparency = NumberSequence.new(0.08, 1)
	corte.Lifetime = NumberRange.new(0.08, 0.13)
	corte.Speed = NumberRange.new(8, 13)
	corte.SpreadAngle = Vector2.new(10, 14)
	corte.EmissionDirection = Enum.NormalId.Front
	corte.Orientation = Enum.ParticleOrientation.VelocityParallel
	corte.LightEmission = 0.7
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

local function choqueDeSoco(pos, dir, peso)
	local look = olhar(dir)
	local cf = CFrame.lookAt(pos, pos + look)
	local flash = parte(C.CorNucleo, Vector3.one * 0.14, cf, 1)
	claraoContato(flash, math.min(peso, 1.15))
	local luz = Instance.new("PointLight")
	luz.Color, luz.Brightness, luz.Range, luz.Parent = C.CorNucleo, 1.8 * peso, 6, flash
	animar(luz, 0.08, { Brightness = 0 })
	Debris:AddItem(flash, 0.15)
	marcaCrescente(cf, 1.55 * math.min(peso, 1.15), 0.13)
	beamDirecao(cf, 2.05 * math.min(peso, 1.15), 0.4, 0.11)
	faiscasFrente(cf, math.min(peso, 1.15), 6)
	poeiraBaixa(pos)
end

function E.criarCarga(personagem)
	local m = mao(personagem)
	local hrp = personagem:FindFirstChild("HumanoidRootPart")
	if not m or not hrp then return nil end

	local nucleo = parte(C.CorNucleo, Vector3.one * 0.2, m.CFrame, 0.28, "bola")
	local luz = Instance.new("PointLight")
	luz.Color, luz.Brightness, luz.Range, luz.Parent = C.Cor, 0.5, 4.5, nucleo
	local brilho = Instance.new("ParticleEmitter")
	brilho.Texture = EffectsConfig.texture("Flare")
	brilho.Color = ColorSequence.new(C.Cor, C.CorNucleo)
	brilho.LightEmission, brilho.Lifetime = 0.8, NumberRange.new(0.12, 0.2)
	brilho.Speed, brilho.SpreadAngle = NumberRange.new(0.15, 0.45), Vector2.new(180, 180)
	brilho.Size = NumberSequence.new(0.18, 0)
	brilho.Rate = 10
	brilho.Parent = nucleo
	local giro = Instance.new("ParticleEmitter")
	giro.Texture = EffectsConfig.texture("Twirl")
	giro.Color = ColorSequence.new(C.CorExtra, C.Cor)
	giro.LightEmission, giro.Lifetime = 0.7, NumberRange.new(0.16, 0.26)
	giro.Speed, giro.SpreadAngle = NumberRange.new(0.05, 0.2), Vector2.new(30, 30)
	giro.Size = NumberSequence.new(0.32, 0.08)
	giro.RotSpeed = NumberRange.new(-90, 90)
	giro.Rate = 4
	giro.Parent = nucleo
	E.som("Carga", hrp)

	local acSuga = 0
	local ctl = {}
	function ctl.atualizar(k, noMaximo, dt)
		if not m.Parent then return end
		local p = posPunho(m)
		local pulso = 1 + math.sin(os.clock() * (14 + 16 * k)) * (noMaximo and 0.07 or 0.03)
		nucleo.CFrame = CFrame.new(p)
		nucleo.Size = Vector3.one * (0.18 + 0.22 * k) * pulso
		nucleo.Color = if k >= 0.82 then C.CorNucleo elseif k >= 0.45 then C.Cor else C.CorExtra
		luz.Range, luz.Brightness = 4 + 2.5 * k, 0.45 + 0.7 * k
		brilho.Rate = 8 + 8 * k
		giro.Rate = 3 + 3 * k
		acSuga += dt
		if acSuga > 0.08 - 0.03 * k then
			acSuga = 0
			local origem = p + rng:NextUnitVector() * rng:NextNumber(1.2, 2.2)
			local f = parte(C.Cor, Vector3.one * 0.05, CFrame.new(origem), 1)
			local puxa = Instance.new("ParticleEmitter")
			puxa.Texture = EffectsConfig.texture("Flare")
			puxa.Color = ColorSequence.new(C.Cor, C.CorNucleo)
			puxa.Size = NumberSequence.new(0.12, 0)
			puxa.Transparency = NumberSequence.new(0.15, 1)
			puxa.Lifetime = NumberRange.new(0.12, 0.18)
			puxa.Speed = NumberRange.new(0, 0.1)
			puxa.LightEmission = 0.8
			puxa.Rate = 0
			puxa.Parent = f
			puxa:Emit(1)
			animar(f, 0.16, { CFrame = CFrame.new(p) }, Enum.EasingStyle.Quad)
			Debris:AddItem(f, 0.2)
		end
	end
	function ctl.maximo()
		local p = posPunho(m)
		destaque(personagem, 0.2, C.Cor)
		brilho:Emit(6)
		giro:Emit(3)
		local holder = parte(C.Cor, Vector3.one * 0.08, CFrame.new(p), 1)
		local pulso = Instance.new("ParticleEmitter")
		pulso.Texture = EffectsConfig.texture("Flare")
		pulso.Color = ColorSequence.new(C.CorNucleo, C.Cor)
		pulso.Size = NumberSequence.new(0.28, 0.06)
		pulso.Transparency = NumberSequence.new(0.08, 1)
		pulso.Lifetime = NumberRange.new(0.1, 0.16)
		pulso.Speed = NumberRange.new(0.2, 0.8)
		pulso.SpreadAngle = Vector2.new(180, 180)
		pulso.LightEmission = 0.85
		pulso.Rate = 0
		pulso.Parent = holder
		pulso:Emit(5)
		Debris:AddItem(holder, 0.28)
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
	task.spawn(function()
		local t0 = os.clock()
		local m = mao(personagem)
		if m then
			local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
			a0.Position = Vector3.new(0, 0.08, -0.26)
			a1.Position = Vector3.new(0, -0.08, 0.16)
			local trail = Instance.new("Trail")
			trail.Attachment0, trail.Attachment1 = a0, a1
			trail.Texture = EffectsConfig.texture("Slash")
			trail.TextureMode = Enum.TextureMode.Stretch
			trail.Color = ColorSequence.new(C.CorNucleo, C.Cor)
			trail.Transparency = NumberSequence.new(0.1, 1)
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
			local faisca = Instance.new("ParticleEmitter")
			faisca.Texture = EffectsConfig.texture("Spark")
			faisca.Color = ColorSequence.new(C.CorNucleo, C.Cor)
			faisca.Size = NumberSequence.new(0.14, 0.02)
			faisca.Transparency = NumberSequence.new(0.1, 1)
			faisca.Lifetime = NumberRange.new(0.08, 0.12)
			faisca.Speed = NumberRange.new(2, 5)
			faisca.SpreadAngle = Vector2.new(18, 18)
			faisca.LightEmission = 0.75
			faisca.Rate = 22
			faisca.Parent = m
			task.delay(dur, function()
				faisca.Enabled = false
			end)
			Debris:AddItem(faisca, dur + 0.2)
		end
		while os.clock() - t0 < dur and hrp.Parent do
			task.wait()
		end
	end)
end

function E.impacto(pos, dir, personagem, participante)
	choqueDeSoco(pos, dir, 1.12)
	local ancora = parte(C.Cor, Vector3.one * 0.08, CFrame.new(pos), 1)
	E.som("Impacto", ancora)
	Debris:AddItem(ancora, 4)
end

function E.quique(pos, normal)
	local look = olhar(normal)
	local cf = CFrame.lookAt(pos, pos + look)
	local holder = parte(C.CorNucleo, Vector3.one * 0.1, cf, 1)
	claraoContato(holder, 0.85)
	Debris:AddItem(holder, 0.16)
	marcaCrescente(cf, 1.1, 0.11)
	beamDirecao(cf, 1.25, 0.28, 0.1)
	faiscasFrente(cf, 0.85, 4)
end

return E

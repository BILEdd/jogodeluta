--!strict
--[[ Efeitos dos quatro golpes, com a mesma interface que os scripts cliente já usam.
     Cada golpe tem prep, rastro e hit próprios:
       Starter  - garras que se fecham (ciano + dourado)
       Ender    - selo no chão e lança que desce (violeta profundo)
       Extender - cortes cruzados (azul)
       Counter  - hexágono que estilhaça (branco + violeta)
     Hit interno de Starter/Ender usa o relógio da sequência (Agarrar/Sequencia), não o evento Hit.
     Finais de Starter/Ender/Extender/Counter desenham no evento do combo; Hit só mostra número. ]]
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Effects"):WaitForChild("AstralKit"))

local rng = Random.new()

local NATIVOS: { [string]: { any } } = {
	Avanco = { "action_jump.mp3", 0.8 }, Agarrar = { "action_get_up.mp3", 1.5 },
	SocoLeve = { "action_jump_land.mp3", 1.5 }, SocoMedio = { "action_jump_land.mp3", 1.1 },
	SocoPesado = { "action_jump_land.mp3", 0.75 }, Arremesso = { "action_jump.mp3", 0.55 },
	Queda = { "action_jump_land.mp3", 0.5 },
	Postura = { "action_get_up.mp3", 1.7 }, Esquiva = { "action_jump.mp3", 1.6 },
	Impacto = { "action_jump_land.mp3", 0.65 },
}

local ESTILO: { [string]: { cor: Color3, extra: Color3 } } = {
	Starter = { cor = Kit.Ciano, extra = Kit.Ouro },
	Ender = { cor = Kit.Violeta, extra = Kit.Profundo },
	Extender = { cor = Kit.Azul, extra = Kit.Ciano },
	Counter = { cor = Kit.Violeta, extra = Kit.Branco },
}

local function look(dir: Vector3?): Vector3
	return if dir and dir.Magnitude > 0.05 then dir.Unit else Vector3.new(0, 0, -1)
end

local function hands(character: Model): { BasePart }
	local list: { BasePart } = {}
	for _, name in { "RightHand", "LeftHand" } do
		local part = Kit.limb(character, name)
		if part then
			table.insert(list, part)
		end
	end
	return list
end

local function contato(nome: string, pos: Vector3, dir: Vector3?, peso: number, casca: boolean?)
	local s = ESTILO[nome]
	local d = look(dir)
	local cf = CFrame.lookAt(pos, pos + d)
	local puff = casca ~= false
	if nome == "Starter" then
		for side = -1, 1, 2 do
			Kit.crescent(cf * CFrame.Angles(0, 0, side * math.pi / 2), 1.9 * peso, 0.55, 0.15, s.cor, side * 0.7)
		end
		Kit.sparks(pos, "Claw", s.cor, 2, 1.35 * peso, 2, 0.14)
		Kit.sparks(pos, "Claw", s.extra, 1, 0.7 * peso, 1.2, 0.1)
		Kit.ring(cf, 2.1 * peso, 0.3, 0.12, s.extra, 0.18)
		Kit.flash(pos, 1.25 * peso, s.extra, 0.07)
		if puff then
			Kit.smoke(pos, 1.05 * peso, 3, 0.34, s.cor)
		end
		Kit.impact(pos, s.cor, 1.15 * peso, 0.1)
	elseif nome == "Ender" then
		Kit.ring(cf, 0.3, 2.6 * peso, 0.18, s.cor, 0.36)
		Kit.crescent(cf * CFrame.Angles(math.rad(70), 0, 0), 2.1 * peso, 0.52, 0.16, s.extra, 0.3)
		Kit.sparks(pos, "Magic", s.extra, 4, 1.7 * peso, 4, 0.22)
		Kit.hexagon(cf * CFrame.Angles(math.pi / 2, 0, 0), 1.35 * peso, s.cor, 0.16, 0.45)
		Kit.flash(pos, 1.85 * peso, s.cor, 0.09)
		if puff then
			Kit.smoke(pos, 1.2 * peso, 4, 0.38, s.cor)
		end
		Kit.impact(pos, s.cor, 1.45 * peso, 0.12)
	elseif nome == "Extender" then
		for side = -1, 1, 2 do
			Kit.crescent(cf * CFrame.Angles(0, 0, side * math.pi / 4), 2.2 * peso, 0.4, 0.13, s.cor, 0)
		end
		Kit.sparks(pos, "KenneySlash", s.cor, 2, 1.2 * peso, 3, 0.11)
		Kit.sparks(pos, "KenneySlash", s.extra, 1, 0.85 * peso, 2, 0.09)
		Kit.ring(cf, 0.16, 1.8 * peso, 0.12, s.extra, 0.14)
		Kit.flash(pos, 1.45 * peso, s.cor, 0.08)
		if puff then
			Kit.smoke(pos, 1.15 * peso, 4, 0.36, s.cor)
		end
		Kit.impact(pos, s.cor, 1.3 * peso, 0.11)
	else
		Kit.hexagon(cf, 1.8 * peso, s.extra, 0.18, 0.8)
		Kit.hexagon(cf * CFrame.Angles(0, math.pi / 6, 0), 1.25 * peso, s.cor, 0.14, -0.55)
		Kit.ring(cf, 0.28, 2.3 * peso, 0.16, s.cor, 0.28)
		Kit.shards(pos, d, 0.7, math.floor(7 * peso), 1.3 * peso, s.extra, 0.14)
		Kit.sparks(pos, "Hex", s.extra, 3, 0.9 * peso, 8, 0.12)
		Kit.flash(pos, 1.65 * peso, s.extra, 0.08)
		if puff then
			Kit.smoke(pos, 1.25 * peso, 4, 0.4, s.cor)
		end
		Kit.impact(pos, s.extra, 1.4 * peso, 0.12)
	end
end

local function criar(C: any, nome: string, pasta: Folder): any
	local s = ESTILO[nome]
	local E: any = { Pasta = pasta }

	function E.som(som: string, em: Instance, pitch: number?)
		local id, vel = C.Sons[som], pitch or 1
		if not id or id == "" then
			local n = NATIVOS[som]
			if not n then
				return
			end
			id, vel = "rbxasset://sounds/" .. n[1], vel * n[2]
		end
		local sound = Instance.new("Sound")
		sound.SoundId, sound.PlaybackSpeed, sound.Volume = id, vel * rng:NextNumber(0.94, 1.06), 1
		sound.RollOffMaxDistance = 90
		sound.Parent = em
		sound:Play()
		Debris:AddItem(sound, 4)
	end

	function E.criarCarga(character: Model): any
		local members = hands(character)
		if #members == 0 then
			return nil
		end
		local acc, turn = 0, 0
		local ctl = {}
		function ctl.atualizar(k: number, _max: boolean?, dt: number?)
			acc += dt or 1 / 60
			if acc < 0.06 then
				return
			end
			acc, turn = 0, turn + 1
			local hand = members[turn % #members + 1]
			if nome == "Extender" then
				local from = hand.Position + rng:NextUnitVector() * (1.6 + k * 0.9)
				Kit.shards(from, hand.Position - from, 0.04, 2, 0.4 + k * 0.35, s.cor, 0.1)
				Kit.sparks(hand.Position, "Flare", if k > 0.7 then Kit.Branco else s.cor, 2, 0.4 + k * 0.25, 0.25, 0.09)
			elseif nome == "Starter" then
				Kit.sparks(hand.Position, "Claw", s.cor, 1, 0.45 + k * 0.2, 0.4, 0.1)
			elseif nome == "Ender" then
				Kit.ring(CFrame.new(hand.Position) * CFrame.Angles(turn * 0.5, 0, 0), 0.7 + k * 0.3, 0.2, 0.12, s.cor, 0.1)
			else
				Kit.hexagon(CFrame.new(hand.Position), 0.7 + k * 0.25, s.extra, 0.12, 0.4)
			end
		end
		function ctl.maximo()
			for _, hand in members do
				Kit.flash(hand.Position, 1.6, s.cor, 0.1)
				if nome == "Extender" then
					Kit.sparks(hand.Position, "Twirl", s.extra, 2, 0.8, 1.5, 0.12)
				end
			end
		end
		function ctl.destruir() end
		return ctl
	end

	function E.investida(character: Model, _dir: Vector3?, duration: number)
		local root = Kit.limb(character, "HumanoidRootPart")
		if nome == "Starter" then
			for _, hand in hands(character) do
				Kit.trail(hand, duration, s.cor, 0.55)
				Kit.sparks(hand.Position, "Claw", s.extra, 1, 0.5, 1, 0.1)
			end
		elseif nome == "Ender" then
			for _, hand in hands(character) do
				Kit.trail(hand, duration, s.cor, 0.78)
			end
			if root then
				Kit.smoke(root.Position - Vector3.new(0, 2.4, 0), 0.9, 3, 0.3, s.cor)
			end
		elseif nome == "Extender" then
			for _, hand in hands(character) do
				Kit.trail(hand, duration, s.cor, 0.7)
				Kit.trail(hand, duration, s.extra, 0.32)
			end
		else
			local right = Kit.limb(character, "RightHand")
			Kit.trail(right, duration, s.extra, 0.62)
		end
		if not root then
			return
		end
		Kit.highlight(character, s.cor, 0.16)
		if nome ~= "Counter" then
			Kit.shards(root.Position, -root.CFrame.LookVector, 0.2, 3, 1.6, s.cor, 0.12)
		end
		for i = 0, math.clamp(math.floor(duration / 0.06), 0, 4) do
			task.delay(i * 0.06, function()
				if root.Parent then
					Kit.afterimage(character, s.cor, 0.14)
				end
			end)
		end
	end

	function E.impacto(pos: Vector3, dir: Vector3?, _character: Model?, _participant: boolean?)
		local function draw()
			-- Ender no chão: a fumaça fica só em Kit.ground
			contato(nome, pos, dir, 1.15, nome ~= "Ender")
			if nome == "Ender" then
				Kit.pillar(pos, 11, 2.4, s.cor, 0.26)
				Kit.ground(pos, 5.8, s.cor)
			elseif nome == "Starter" then
				Kit.ring(CFrame.lookAt(pos, pos + look(dir)), 0.35, 2.8, 0.18, s.extra, 0.22)
			end
		end
		-- o servidor do Ender espera 0,16 s depois de Final antes do dano
		if nome == "Ender" then
			task.delay(0.16, draw)
			return
		end
		draw()
	end

	function E.quique(pos: Vector3, normal: Vector3?)
		local n = look(normal)
		local cf = CFrame.lookAt(pos, pos + n)
		Kit.ring(cf, 0.4, 3.6, 0.22, s.cor, 0.32)
		Kit.shards(pos, n, 0.6, 5, 1.2, s.cor, 0.16)
		Kit.ground(pos, 4.2, s.cor)
	end

	function E.rastro(from: Vector3, to: Vector3, cfBase: CFrame, side: { number }, force: number?)
		local mid = (from + to) / 2
		local chord = to - from
		if chord.Magnitude < 0.2 then
			return
		end
		local bulge = cfBase.RightVector * (side[1] or 0) + Vector3.yAxis * (side[2] or 0)
		bulge -= chord.Unit * bulge:Dot(chord.Unit)
		if bulge.Magnitude < 0.05 then
			bulge = Vector3.yAxis - chord.Unit * chord.Unit.Y
		end
		if bulge.Magnitude < 0.05 then
			bulge = cfBase.RightVector - chord.Unit * cfBase.RightVector:Dot(chord.Unit)
		end
		if bulge.Magnitude < 0.05 then
			bulge = chord.Unit:Cross(Vector3.xAxis)
			if bulge.Magnitude < 0.05 then
				bulge = chord.Unit:Cross(Vector3.zAxis)
			end
		end
		local radius = math.max(chord.Magnitude * 0.5, 0.9)
		local y = bulge.Unit
		local x = y:Cross(chord.Unit:Cross(y)).Unit
		if nome == "Starter" then
			Kit.shards(mid, chord.Unit, 0.18, 3, 1.05, s.cor, 0.1)
			Kit.sparks(mid, "Claw", s.extra, 1, 0.7, 2, 0.1)
		elseif nome == "Ender" then
			Kit.crescent(CFrame.fromMatrix(mid - y * radius * 0.45, x, y), radius, 0.32 + (force or 1) * 0.08, 0.13, s.cor, 0)
		elseif nome == "Extender" then
			Kit.crescent(CFrame.fromMatrix(mid, x, y) * CFrame.Angles(0, 0, math.pi / 5), radius * 0.9, 0.28, 0.11, s.cor, 0)
			Kit.crescent(CFrame.fromMatrix(mid, x, y) * CFrame.Angles(0, 0, -math.pi / 5), radius * 0.9, 0.28, 0.11, s.extra, 0)
		else
			Kit.shards(from, chord.Unit, 0.12, 3, 1.3, s.extra, 0.1)
		end
	end

	function E.carga(pos: Vector3)
		if nome == "Ender" then
			Kit.sparks(pos, "Magic", s.cor, 2, 0.5, 1.1, 0.1)
			Kit.ring(CFrame.new(pos), 0.55, 0.18, 0.09, s.extra, 0.08)
		else
			Kit.sparks(pos, "Flare", s.cor, 2, 0.45, 1.1, 0.09)
		end
	end

	function E.presa(pos: Vector3, dir: Vector3?)
		local d = look(dir)
		local cf = CFrame.lookAt(pos, pos + d)
		Kit.sparks(pos, "Claw", s.cor, 2, 0.62, 1.2, 0.12)
		Kit.ring(cf, 0.22, 0.85, 0.14, s.extra, 0.1)
		Kit.sparks(pos, "Flare", s.extra, 1, 0.4, 0.6, 0.1)
	end

	function E.golpe(pos: Vector3, dir: Vector3?, force: number?, _participant: boolean?)
		local f = math.clamp(force or 1, 1, 4)
		local chao = f >= 3 and nome == "Ender"
		contato(nome, pos, dir, 0.7 + f * 0.12, not chao)
		if nome == "Starter" then
			local d = look(dir)
			Kit.crescent(CFrame.lookAt(pos, pos + d) * CFrame.Angles(0, 0, (f - 2) * 0.35), 1.15 + f * 0.18, 0.22, 0.1, s.extra, f * 0.12)
		elseif nome == "Ender" and f >= 2 then
			Kit.hexagon(CFrame.lookAt(pos, pos + look(dir)), 1.1 + f * 0.15, s.extra, 0.12, 0.4)
		end
		if chao then
			Kit.ground(pos, 5.2, s.cor)
		end
	end

	function E.ativar(character: Model, duration: number, _participant: boolean?)
		local root = Kit.limb(character, "HumanoidRootPart")
		if not root then
			return
		end
		Kit.highlight(character, s.cor, math.min(duration, 0.4))
		if nome == "Ender" then
			Kit.pillar(root.Position, 8, 2.1, s.cor, 0.32)
			Kit.ground(root.Position, 4.8, s.cor)
		elseif nome == "Starter" then
			for _, hand in hands(character) do
				Kit.sparks(hand.Position, "Claw", s.cor, 2, 0.7, 1, 0.12)
			end
		elseif nome == "Counter" then
			Kit.hexagon(root.CFrame * CFrame.new(0, 0.3, -1.6), 1.8, s.extra, 0.28, 0.5)
		else
			Kit.ring(root.CFrame * CFrame.new(0, -2.2, 0) * CFrame.Angles(math.pi / 2, 0, 0), 2.4, 0.8, 0.22, s.cor, 0.18)
		end
		for _, hand in hands(character) do
			Kit.trail(hand, math.min(duration, 0.32), s.cor, 0.42)
		end
	end

	function E.ondaDeChoque(cf: any, _radius: number?, _duration: number?, _color: Color3?, _width: number?)
		if nome ~= "Counter" then
			return
		end
		local pos: Vector3 = if typeof(cf) == "CFrame" then cf.Position else cf
		local center = pos + Vector3.new(0, 2.7, 0)
		Kit.hexagon(CFrame.new(center), 2.2, s.extra, 0.36, 0.6)
		Kit.hexagon(CFrame.new(center) * CFrame.Angles(0, math.pi / 3, 0), 1.5, s.cor, 0.3, -0.5)
		Kit.sparks(center, "Hex", s.extra, 2, 1.1, 1, 0.12)
	end

	return E
end

return criar

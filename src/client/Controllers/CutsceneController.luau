--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleConfig = require(Shared.Config.StyleConfig)

-- deslocamentos relativos ao personagem (-Z = à frente)
type Shot = { time: number, from: Vector3, to: Vector3, look: string, fov0: number, fov1: number, text: string?, cut: boolean? }

local function shot(time: number, from: Vector3, to: Vector3, look: string, fov0: number, fov1: number, text: string?, cut: boolean?): Shot
	return { time = time, from = from, to = to, look = look, fov0 = fov0, fov1 = fov1, text = text, cut = cut }
end
local V = Vector3.new

local SCENES: { [string]: { Shot } } = {
	Despertar = {
		shot(1.0, V(1, 2, -13), V(2, 1.4, -8), "body", 55, 50, "DESPERTAR"),
		shot(0.9, V(4.2, 0.6, -3.6), V(3.4, 0.4, -2.8), "hand", 40, 30, nil, true),
		shot(0.6, V(5.4, 1.6, -3.8), V(4.8, 1.3, -3.2), "hand", 34, 28, "a braçadeira desperta"),
		shot(1.1, V(-3, -1.2, -7), V(-1, -0.6, -9), "body", 62, 70, "MANOPLA DE RUA", true),
	},
	Demonstracao = {
		shot(2.2, V(7, 3, -9), V(-7, 2, -9), "body", 55, 55, "DEMONSTRAÇÃO"),
		shot(1.8, V(4.5, 1.2, -1.8), V(3.8, -0.4, -2.6), "hand", 34, 28, "couro e placas de aço", true),
		shot(1.8, V(5, 0.5, 2.5), V(4, 0.2, -1), "hand", 30, 36, "costuras e rebites", true),
		shot(2.0, V(0, 9, -8), V(0, 3, -12), "body", 65, 55, "impacto seco", true),
		shot(1.8, V(-6, -1.6, -6), V(-3, -1.6, -7), "head", 60, 48, nil, true),
	},
	Especial = {
		shot(0.9, V(-4, -1.6, -7), V(-3, -1.8, -6), "body", 60, 48, "SEQUÊNCIA FINAL"),
		shot(0.65, V(5.6, 2.2, -5), V(4.8, 2.6, -4.2), "hand", 38, 32, nil, true),
		shot(1.25, V(9, 1, -2), V(5, 7, 8), "body", 55, 72, nil, true),
		shot(0.55, V(2.6, 2, -8), V(2, 1.9, -6.8), "head", 40, 32, nil, true),
		shot(1.15, V(5, 3, -11), V(8, 6, -16), "body", 56, 64, nil, true),
	},
}

local CutsceneController = {}
CutsceneController.playing = false
local stopCurrent: (() -> ())? = nil

local function targetOf(character: Model, name: string): Vector3?
	local partName = if name == "hand" then "RightHand" elseif name == "head" then "Head" else "HumanoidRootPart"
	local part = character:FindFirstChild(partName)
	return if part and part:IsA("BasePart") then part.Position else nil
end

local function overlay(): (ScreenGui, TextLabel, TextButton)
	local gui = Instance.new("ScreenGui")
	gui.Name = "PulsoCutscene"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 20
	for _, y in { 0, 0.9 } do
		local bar = Instance.new("Frame")
		bar.BackgroundColor3 = Color3.fromRGB(8, 8, 14)
		bar.BorderSizePixel = 0
		bar.Position = UDim2.fromScale(0, y)
		bar.Size = UDim2.fromScale(1, 0.1)
		bar.Parent = gui
	end
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Position = UDim2.fromScale(0.05, 0.79)
	text.Size = UDim2.fromScale(0.7, 0.07)
	text.Font = Enum.Font.GothamBlack
	text.TextScaled = true
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.TextColor3 = Color3.fromRGB(245, 250, 255)
	text.TextStrokeColor3 = Color3.fromRGB(139, 43, 37)
	text.TextStrokeTransparency = 0.2
	text.Parent = gui
	local skip = Instance.new("TextButton")
	skip.AnchorPoint = Vector2.new(1, 0.5)
	skip.Position = UDim2.fromScale(0.97, 0.95)
	skip.Size = UDim2.fromOffset(180, 36)
	skip.BackgroundColor3 = Color3.fromRGB(39, 36, 32)
	skip.TextColor3 = Color3.fromRGB(190, 158, 112)
	skip.Font = Enum.Font.GothamBold
	skip.TextSize = 14
	skip.Text = "PULAR  [Backspace]"
	skip.Parent = gui
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return gui, text, skip
end

function CutsceneController.stop()
	if stopCurrent then
		stopCurrent()
	end
end

function CutsceneController.play(name: string): boolean
	local scene = SCENES[name]
	local character = Players.LocalPlayer.Character
	local camera = workspace.CurrentCamera
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if CutsceneController.playing or not (scene and character and camera and root and humanoid) then
		return false
	end
	CutsceneController.playing = true

	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	local origin = CFrame.lookAt(root.Position, root.Position + look)
	local startCF, startFov = camera.CFrame, camera.FieldOfView
	local gui, text, skip = overlay()
	camera.CameraType = Enum.CameraType.Scriptable

	local total = 0
	for _, s in scene do
		total += s.time
	end
	local started = os.clock()
	local BLEND = 0.45
	local connections: { RBXScriptConnection } = {}
	local finished = false
	local lastCF, lastFov = startCF, startFov
	local returning: number? = nil

	local function finish()
		if finished then
			return
		end
		finished = true
		stopCurrent = nil
		CutsceneController.playing = false
		RunService:UnbindFromRenderStep("PulsoCutscene")
		for _, c in connections do
			c:Disconnect()
		end
		gui:Destroy()
		local cam = workspace.CurrentCamera
		if cam then
			cam.CameraType = Enum.CameraType.Custom
			cam.FieldOfView = startFov
			local h = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			if h then
				cam.CameraSubject = h
			end
		end
	end
	stopCurrent = finish

	local function beginReturn()
		if not returning then
			returning = os.clock()
			gui.Enabled = false
		end
	end
	table.insert(connections, skip.Activated:Connect(beginReturn))
	table.insert(connections, UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == StyleConfig.Keys.Skip then
			beginReturn()
		end
	end))
	table.insert(connections, humanoid.Died:Connect(finish))
	table.insert(connections, character.AncestryChanged:Connect(function()
		if not character:IsDescendantOf(workspace) then
			finish()
		end
	end))

	RunService:BindToRenderStep("PulsoCutscene", Enum.RenderPriority.Camera.Value + 1, function()
		local elapsed = os.clock() - started
		if elapsed >= total then
			beginReturn()
		end
		if returning then
			-- retorno suave para a câmera do jogador
			local a = math.min(1, (os.clock() - returning) / BLEND)
			local e = a * a * (3 - 2 * a)
			camera.CFrame = lastCF:Lerp(startCF + (root.Position - origin.Position), e)
			camera.FieldOfView = lastFov + (startFov - lastFov) * e
			if a >= 1 then
				finish()
			end
			return
		end
		local acc = 0
		for index, s in scene do
			if elapsed < acc + s.time or index == #scene then
				local a = math.clamp((elapsed - acc) / s.time, 0, 1)
				local e = a * a * (3 - 2 * a)
				local focus = targetOf(character, s.look) or root.Position
				local position = origin:PointToWorldSpace(s.from:Lerp(s.to, e))
				local cf = CFrame.lookAt(position, focus)
				if index == 1 and elapsed < BLEND then
					local b = elapsed / BLEND
					cf = startCF:Lerp(cf, b * b * (3 - 2 * b))
				end
				camera.CFrame = cf
				camera.FieldOfView = s.fov0 + (s.fov1 - s.fov0) * e
				text.Text = s.text or ""
				lastCF, lastFov = cf, camera.FieldOfView
				break
			end
			acc += s.time
		end
	end)
	return true
end

return CutsceneController

--!strict
-- VISUAL DO MENU: fosco e discreto. Sem neon, sem ciano/violeta, sem brilho.
-- Use SOMENTE as cores daqui. Para mudar o visual do menu inteiro, mude só este bloco.
local Theme = {
	Fundo = Color3.fromRGB(24, 23, 22),
	Painel = Color3.fromRGB(40, 38, 36),
	Borda = Color3.fromRGB(78, 73, 67),
	Texto = Color3.fromRGB(232, 227, 218),
	Suave = Color3.fromRGB(150, 143, 133),
	Destaque = Color3.fromRGB(190, 164, 122), -- areia
	Acao = Color3.fromRGB(129, 71, 61), -- vermelho tijolo
	Areia = Color3.fromRGB(157, 135, 95), -- placas de destaque
	Placa = Color3.fromRGB(76, 73, 68), -- botões e vagas
	Contorno = Color3.fromRGB(18, 17, 16),
	Titulo = Enum.Font.GothamBlack,
	Forte = Enum.Font.GothamBold,
	Corpo = Enum.Font.Gotham,
}

function Theme.make(class: string, props: { [string]: any }, parent: Instance?): any
	local inst: any = Instance.new(class)
	for k, v in props do
		inst[k] = v
	end
	inst.Parent = parent
	return inst
end

function Theme.panel(props: { [string]: any }, parent: Instance, stroke: Color3?): Frame
	props.BackgroundColor3 = props.BackgroundColor3 or Theme.Fundo
	props.BorderSizePixel = 0
	props.BackgroundTransparency = props.BackgroundTransparency or 0.12
	local f = Theme.make("Frame", props, parent)
	Theme.make("UICorner", { CornerRadius = UDim.new(0, 16) }, f)
	Theme.make("UIStroke", { Color = stroke or Theme.Contorno, Thickness = 4 }, f)
	return f
end

function Theme.label(text: string, size: number, color: Color3, font: Enum.Font, props: { [string]: any }, parent: Instance): TextLabel
	props.Text, props.TextSize, props.TextColor3, props.Font = text, size, color, font
	props.BackgroundTransparency = 1
	props.TextStrokeColor3 = props.TextStrokeColor3 or Theme.Contorno
	props.TextStrokeTransparency = props.TextStrokeTransparency or 0.2
	return Theme.make("TextLabel", props, parent)
end

-- placa estilo stud fosco: contorno grosso, face em degradê e base mais escura
function Theme.plate(button: GuiObject)
	Theme.make("UICorner", { CornerRadius = UDim.new(0, 10) }, button)
	Theme.make("UIStroke", { Color = Theme.Contorno, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, button)
	Theme.make("UIGradient", { Rotation = 90, Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(0.82, Color3.fromRGB(205, 205, 205)),
		ColorSequenceKeypoint.new(0.83, Color3.fromRGB(125, 125, 125)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(125, 125, 125)),
	}) }, button)
end

function Theme.button(text: string, props: { [string]: any }, parent: Instance): TextButton
	props.Text = text
	props.TextColor3 = props.TextColor3 or Theme.Texto
	props.Font = Theme.Forte
	props.TextSize = props.TextSize or 13
	props.BackgroundColor3 = props.BackgroundColor3 or Theme.Placa
	props.BorderSizePixel = 0
	props.TextStrokeColor3 = Theme.Contorno
	props.TextStrokeTransparency = 0.2
	local b = Theme.make("TextButton", props, parent)
	Theme.plate(b)
	return b
end

function Theme.screen(name: string, parent: Instance, order: number): ScreenGui
	local gui = Theme.make("ScreenGui", { Name = name, ResetOnSpawn = false, DisplayOrder = order, IgnoreGuiInset = false }, parent)
	local scale = Instance.new("UIScale")
	local root = Theme.make("Frame", { Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, gui)
	scale.Parent = root
	local function fit()
		local cam = workspace.CurrentCamera
		if cam then
			local v = cam.ViewportSize
			local s = math.clamp(math.min(v.X / 1100, v.Y / 650), 0.55, 1.3)
			scale.Scale = s
			root.Size = UDim2.fromScale(1 / s, 1 / s)
		end
	end
	fit()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	end
	return gui
end

return Theme

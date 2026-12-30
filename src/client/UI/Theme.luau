--!strict
local Theme = {
	Grafite = Color3.fromRGB(21, 23, 32),
	Painel = Color3.fromRGB(34, 37, 48),
	Ciano = Color3.fromRGB(60, 230, 255),
	Violeta = Color3.fromRGB(150, 90, 255),
	Ouro = Color3.fromRGB(222, 184, 105),
	Texto = Color3.fromRGB(245, 250, 255),
	Suave = Color3.fromRGB(150, 156, 178),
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
	props.BackgroundColor3 = props.BackgroundColor3 or Theme.Grafite
	props.BorderSizePixel = 0
	local f = Theme.make("Frame", props, parent)
	Theme.make("UICorner", { CornerRadius = UDim.new(0, 10) }, f)
	Theme.make("UIStroke", { Color = stroke or Theme.Violeta, Thickness = 1.5, Transparency = 0.35 }, f)
	return f
end

function Theme.label(text: string, size: number, color: Color3, font: Enum.Font, props: { [string]: any }, parent: Instance): TextLabel
	props.Text, props.TextSize, props.TextColor3, props.Font = text, size, color, font
	props.BackgroundTransparency = 1
	return Theme.make("TextLabel", props, parent)
end

function Theme.button(text: string, props: { [string]: any }, parent: Instance): TextButton
	props.Text = text
	props.TextColor3 = props.TextColor3 or Theme.Texto
	props.Font = Theme.Forte
	props.TextSize = props.TextSize or 13
	props.BackgroundColor3 = props.BackgroundColor3 or Theme.Painel
	props.BorderSizePixel = 0
	local b = Theme.make("TextButton", props, parent)
	Theme.make("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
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

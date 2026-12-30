--!strict
local Theme = {
	Grafite = Color3.fromRGB(20, 19, 18),
	Painel = Color3.fromRGB(39, 36, 32),
	Vermelho = Color3.fromRGB(139, 43, 37),
	Couro = Color3.fromRGB(82, 53, 38),
	Bronze = Color3.fromRGB(165, 125, 78),
	Texto = Color3.fromRGB(239, 229, 207),
	Suave = Color3.fromRGB(168, 158, 141),
	Titulo = Enum.Font.GothamBlack,
	Forte = Enum.Font.GothamBold,
	Corpo = Enum.Font.Gotham,
}

function Theme.make(class: string, props: { [string]: any }, parent: Instance?): any
	local inst: any = Instance.new(class)
	for key, value in props do inst[key] = value end
	inst.Parent = parent
	return inst
end

function Theme.panel(props: { [string]: any }, parent: Instance, stroke: Color3?): Frame
	props.BackgroundColor3 = props.BackgroundColor3 or Theme.Grafite
	props.BorderSizePixel = 0
	local frame = Theme.make("Frame", props, parent)
	Theme.make("UICorner", { CornerRadius = UDim.new(0, 6) }, frame)
	Theme.make("UIStroke", { Color = stroke or Theme.Vermelho, Thickness = 1.25, Transparency = 0.26 }, frame)
	return frame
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
	local button = Theme.make("TextButton", props, parent)
	Theme.make("UICorner", { CornerRadius = UDim.new(0, 5) }, button)
	return button
end

function Theme.screen(name: string, parent: Instance, order: number): ScreenGui
	local gui = Theme.make("ScreenGui", {
		Name = name, ResetOnSpawn = false, DisplayOrder = order, IgnoreGuiInset = false,
	}, parent)
	local scale = Instance.new("UIScale")
	local root = Theme.make("Frame", { Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, gui)
	scale.Parent = root
	local function fit()
		local camera = workspace.CurrentCamera
		if camera then
			local viewport = camera.ViewportSize
			local value = math.clamp(math.min(viewport.X / 1100, viewport.Y / 650), 0.55, 1.3)
			scale.Scale = value
			root.Size = UDim2.fromScale(1 / value, 1 / value)
		end
	end
	fit()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	end
	return gui
end

return Theme

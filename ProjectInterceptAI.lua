--[[
	Project Intercept AI - واجهة عربية محلية
	ضع هذا الملف كـ LocalScript داخل StarterPlayerScripts أو StarterGui.
	الواجهة لا تنفذ شراءً أو بناءً أو تحكماً باللعبة؛ تُفعّل هذه الوظائف
	فقط بعد توفر واجهات رسمية موثوقة ومسموح بها.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local COLORS = {
	background = Color3.fromRGB(13, 20, 17),
	panel = Color3.fromRGB(23, 34, 28),
	cardAlt = Color3.fromRGB(25, 38, 31),
	border = Color3.fromRGB(66, 89, 68),
	green = Color3.fromRGB(119, 164, 91),
	gold = Color3.fromRGB(198, 164, 91),
	text = Color3.fromRGB(235, 239, 226),
	muted = Color3.fromRGB(160, 174, 155),
	red = Color3.fromRGB(206, 117, 91),
}

local function addCorner(instance, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 8)
	corner.Parent = instance
end

local function addStroke(instance, color, thickness)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or COLORS.border
	stroke.Thickness = thickness or 1
	stroke.Parent = instance
end

local function createLabel(parent, text, size, color, bold)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = size
	label.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
	label.Text = text
	label.TextColor3 = color or COLORS.text
	label.TextSize = 14
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Right
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.Parent = parent
	return label
end

local function createButton(parent, text, color, enabled)
	local button = Instance.new("TextButton")
	button.AutoButtonColor = enabled
	button.BackgroundColor3 = color
	button.BorderSizePixel = 0
	button.Font = Enum.Font.GothamBold
	button.Size = UDim2.new(0, 130, 0, 38)
	button.Text = text
	button.TextColor3 = enabled and COLORS.text or COLORS.muted
	button.TextSize = 13
	button.TextWrapped = true
	button.Active = enabled
	button.Selectable = enabled
	button.Parent = parent
	addCorner(button, 7)
	return button
end

local screen = Instance.new("ScreenGui")
screen.Name = "ProjectInterceptAI"
screen.ResetOnSpawn = false
screen.IgnoreGuiInset = true
screen.DisplayOrder = 1000
screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screen.Parent = playerGui

local window = Instance.new("Frame")
window.Name = "MainWindow"
window.AnchorPoint = Vector2.new(0.5, 0.5)
window.Position = UDim2.fromScale(0.5, 0.5)
window.Size = UDim2.new(0.9, 0, 0.84, 0)
window.Visible = false
window.BackgroundColor3 = COLORS.background
window.BorderSizePixel = 0
window.Parent = screen
addCorner(window, 12)
addStroke(window, COLORS.border, 1.5)

local sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MinSize = Vector2.new(300, 360)
sizeConstraint.MaxSize = Vector2.new(680, 760)
sizeConstraint.Parent = window

local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 62)
header.BackgroundColor3 = COLORS.panel
header.BorderSizePixel = 0
header.Active = true
header.Parent = window
addCorner(header, 12)

local headerFill = Instance.new("Frame")
headerFill.Size = UDim2.new(1, 0, 0, 14)
headerFill.Position = UDim2.new(0, 0, 1, -14)
headerFill.BackgroundColor3 = COLORS.panel
headerFill.BorderSizePixel = 0
headerFill.Parent = header

local title = createLabel(header, "مساعد Project Intercept", UDim2.new(1, -100, 0, 27), COLORS.text, true)
title.Position = UDim2.new(0, 16, 0, 7)
title.TextSize = 17
title.TextXAlignment = Enum.TextXAlignment.Left

local subtitle = createLabel(header, "لوحة محلية • الوظائف غير المصرح بها معطلة", UDim2.new(1, -100, 0, 18), COLORS.muted, false)
subtitle.Position = UDim2.new(0, 16, 0, 35)
subtitle.TextSize = 10
subtitle.TextXAlignment = Enum.TextXAlignment.Left

local closeButton = Instance.new("TextButton")
closeButton.Name = "Close"
closeButton.AnchorPoint = Vector2.new(1, 0.5)
closeButton.Position = UDim2.new(1, -12, 0.5, 0)
closeButton.Size = UDim2.new(0, 34, 0, 34)
closeButton.BackgroundColor3 = Color3.fromRGB(83, 49, 42)
closeButton.BorderSizePixel = 0
closeButton.Font = Enum.Font.GothamBold
closeButton.Text = "×"
closeButton.TextColor3 = COLORS.text
closeButton.TextSize = 23
closeButton.Parent = header
addCorner(closeButton, 8)
closeButton.Activated:Connect(function()
	window.Visible = false
end)

local statusCard = Instance.new("Frame")
statusCard.Name = "Status"
statusCard.Position = UDim2.new(0, 12, 0, 74)
statusCard.Size = UDim2.new(1, -24, 0, 100)
statusCard.BackgroundColor3 = COLORS.cardAlt
statusCard.BorderSizePixel = 0
statusCard.Parent = window
addCorner(statusCard, 9)

local statusTitle = createLabel(statusCard, "حالة المساعد", UDim2.new(1, -24, 0, 22), COLORS.gold, true)
statusTitle.Position = UDim2.new(0, 12, 0, 8)
statusTitle.TextSize = 14

local statusText = createLabel(statusCard, "متوقف — واجهة محلية فقط، لا تنفذ إجراءات داخل اللعبة", UDim2.new(1, -24, 0, 34), COLORS.muted, false)
statusText.Position = UDim2.new(0, 12, 0, 31)
statusText.TextSize = 12

local toggleButton = createButton(statusCard, "تشغيل المساعد", COLORS.green, true)
toggleButton.AnchorPoint = Vector2.new(0, 1)
toggleButton.Position = UDim2.new(0, 12, 1, -8)
toggleButton.Size = UDim2.new(1, -24, 0, 29)

local isRunning = false
toggleButton.Activated:Connect(function()
	isRunning = not isRunning
	if isRunning then
		toggleButton.Text = "إيقاف المساعد"
		toggleButton.BackgroundColor3 = COLORS.red
		statusText.Text = "نشط محلياً — لا توجد أوامر لعب مفعلة"
		statusText.TextColor3 = COLORS.green
	else
		toggleButton.Text = "تشغيل المساعد"
		toggleButton.BackgroundColor3 = COLORS.green
		statusText.Text = "متوقف — واجهة محلية فقط، لا تنفذ إجراءات داخل اللعبة"
		statusText.TextColor3 = COLORS.muted
	end
end)

local scroll = Instance.new("ScrollingFrame")
scroll.Name = "Sections"
scroll.Position = UDim2.new(0, 12, 0, 184)
scroll.Size = UDim2.new(1, -24, 1, -196)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 5
scroll.ScrollBarImageColor3 = COLORS.green
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new()
scroll.ScrollingDirection = Enum.ScrollingDirection.Y
scroll.Parent = window

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 9)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = scroll

local function createSection(parent, heading, detail, actions)
	local card = Instance.new("Frame")
	card.Name = heading
	card.Size = UDim2.new(1, -6, 0, 0)
	card.AutomaticSize = Enum.AutomaticSize.Y
	card.BackgroundColor3 = COLORS.cardAlt
	card.BorderSizePixel = 0
	card.Parent = parent
	addCorner(card, 9)
	addStroke(card, COLORS.border, 1)

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 10)
	padding.PaddingBottom = UDim.new(0, 10)
	padding.PaddingLeft = UDim.new(0, 12)
	padding.PaddingRight = UDim.new(0, 12)
	padding.Parent = card

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = card

	local headingLabel = createLabel(card, heading, UDim2.new(1, 0, 0, 22), COLORS.gold, true)
	headingLabel.LayoutOrder = 1
	headingLabel.TextSize = 15
	local detailLabel = createLabel(card, detail, UDim2.new(1, 0, 0, 34), COLORS.muted, false)
	detailLabel.LayoutOrder = 2
	detailLabel.TextSize = 12

	for index, action in ipairs(actions) do
		local button = createButton(card, action.label, COLORS.panel, false)
		button.Name = "UnavailableAction" .. index
		button.LayoutOrder = index + 2
		button.Size = UDim2.new(1, 0, 0, 36)
		button.TextXAlignment = Enum.TextXAlignment.Center
	end
	return card
end

createSection(scroll, "شراء الصواريخ", "لا تتوفر حالياً واجهة شراء رسمية موثوقة.", {
	{ label = "الشراء غير متاح" },
})
createSection(scroll, "شراء الدفاعات الجوية", "التكامل مع الشراء معطل إلى حين توفر واجهة مسموح بها.", {
	{ label = "الشراء غير متاح" },
})
createSection(scroll, "تنظيم القاعدة", "أدوات التخطيط والبناء غير متصلة باللعبة.", {
	{ label = "التنظيم غير متاح" },
})
createSection(scroll, "إدارة الميزانية", "الرصيد والإنفاق غير مقروءين من اللعبة؛ لا توجد قيم تقديرية.", {
	{ label = "بيانات الميزانية غير متاحة" },
})

local floatingButton = Instance.new("TextButton")
floatingButton.Name = "FloatingToggleButton"
floatingButton.AnchorPoint = Vector2.new(1, 1)
floatingButton.Position = UDim2.new(1, -22, 1, -120)
floatingButton.Size = UDim2.new(0, 56, 0, 56)
floatingButton.BackgroundColor3 = COLORS.green
floatingButton.BorderSizePixel = 0
floatingButton.Font = Enum.Font.GothamBold
floatingButton.Text = "AI"
floatingButton.TextColor3 = COLORS.text
floatingButton.TextSize = 17
floatingButton.Active = true
floatingButton.Selectable = true
floatingButton.ZIndex = 50
floatingButton.Parent = screen
addCorner(floatingButton, 28)
addStroke(floatingButton, COLORS.gold, 2)

local dragging = false
local dragInput
local dragStart
local startPosition

local floatingDragging = false
local floatingInput
local floatingDragStart
local floatingStartPosition
local floatingMoved = false

header.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPosition = window.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

header.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

floatingButton.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		floatingDragging = true
		floatingInput = input
		floatingDragStart = Vector2.new(input.Position.X, input.Position.Y)
		floatingStartPosition = floatingButton.Position
		floatingMoved = false
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and input == dragInput then
		local delta = input.Position - dragStart
		window.Position = UDim2.new(
			startPosition.X.Scale,
			startPosition.X.Offset + delta.X,
			startPosition.Y.Scale,
			startPosition.Y.Offset + delta.Y
		)
	end

	if floatingDragging
		and (input == floatingInput or input.UserInputType == Enum.UserInputType.MouseMovement) then
		local pointerPosition = Vector2.new(input.Position.X, input.Position.Y)
		local delta = pointerPosition - floatingDragStart
		if delta.Magnitude > 6 then
			floatingMoved = true
		end
		if floatingMoved then
			local viewport = screen.AbsoluteSize
			local buttonSize = floatingButton.AbsoluteSize
			local xOffset = math.clamp(
				floatingStartPosition.X.Offset + delta.X,
				-viewport.X + buttonSize.X,
				-buttonSize.X
			)
			local yOffset = math.clamp(
				floatingStartPosition.Y.Offset + delta.Y,
				-viewport.Y + buttonSize.Y,
				-buttonSize.Y
			)
			floatingButton.Position = UDim2.new(1, xOffset, 1, yOffset)
		end
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if floatingDragging and input == floatingInput then
		floatingDragging = false
		if not floatingMoved then
			window.Visible = not window.Visible
		end
		floatingInput = nil
	end
end)

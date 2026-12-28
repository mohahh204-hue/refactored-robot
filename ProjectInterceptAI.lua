-- Project Intercept AI - LocalScript for StarterPlayerScripts
-- Controls the server-owned Quartermaster NPC through a RemoteEvent.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local controlEvent = ReplicatedStorage:WaitForChild("QuartermasterControl")

local previousGui = playerGui:FindFirstChild("ProjectInterceptAI")
if previousGui then
	previousGui:Destroy()
end

local COLORS = {
	background = Color3.fromRGB(13, 19, 16),
	panel = Color3.fromRGB(23, 32, 26),
	card = Color3.fromRGB(29, 41, 33),
	gold = Color3.fromRGB(225, 185, 85),
	green = Color3.fromRGB(55, 125, 75),
	red = Color3.fromRGB(145, 53, 48),
	text = Color3.fromRGB(235, 240, 235),
	muted = Color3.fromRGB(155, 169, 157),
}

local function corner(object, radius)
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, radius)
	uiCorner.Parent = object
end

local function stroke(object, color, thickness)
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color
	uiStroke.Thickness = thickness or 1
	uiStroke.Parent = object
end

local gui = Instance.new("ScreenGui")
gui.Name = "ProjectInterceptAI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.Parent = playerGui

local floating = Instance.new("TextButton")
floating.Name = "AI_Button"
floating.Size = UDim2.fromOffset(58, 58)
floating.Position = UDim2.new(0, 18, 0.5, -29)
floating.BackgroundColor3 = COLORS.green
floating.Text = "AI"
floating.TextColor3 = COLORS.gold
floating.TextSize = 21
floating.Font = Enum.Font.GothamBold
floating.Active = true
floating.Parent = gui
corner(floating, 29)
stroke(floating, COLORS.gold, 2)

local menu = Instance.new("Frame")
menu.Name = "MainMenu"
menu.AnchorPoint = Vector2.new(0.5, 0.5)
menu.Position = UDim2.fromScale(0.5, 0.5)
menu.Size = UDim2.new(0.9, 0, 0.78, 0)
menu.BackgroundColor3 = COLORS.background
menu.Visible = false
menu.Parent = gui
corner(menu, 14)
stroke(menu, COLORS.gold, 1.5)

local sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MinSize = Vector2.new(300, 360)
sizeConstraint.MaxSize = Vector2.new(470, 600)
sizeConstraint.Parent = menu

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -65, 0, 30)
title.Position = UDim2.fromOffset(15, 8)
title.BackgroundTransparency = 1
title.Text = "PROJECT INTERCEPT AI"
title.TextColor3 = COLORS.gold
title.TextSize = 17
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = menu

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -65, 0, 18)
subtitle.Position = UDim2.fromOffset(15, 37)
subtitle.BackgroundTransparency = 1
subtitle.Text = "تحكم خادمي بـ NPC • لا يتحكم بشخصية اللاعب"
subtitle.TextColor3 = COLORS.muted
subtitle.TextSize = 10
subtitle.Font = Enum.Font.Gotham
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = menu

local closeButton = Instance.new("TextButton")
closeButton.Name = "Close"
closeButton.Size = UDim2.fromOffset(34, 34)
closeButton.Position = UDim2.new(1, -46, 0, 10)
closeButton.BackgroundColor3 = COLORS.red
closeButton.Text = "X"
closeButton.TextColor3 = COLORS.text
closeButton.TextSize = 16
closeButton.Font = Enum.Font.GothamBold
closeButton.Parent = menu
corner(closeButton, 8)

local status = Instance.new("TextLabel")
status.Name = "Status"
status.Size = UDim2.new(1, -30, 0, 42)
status.Position = UDim2.fromOffset(15, 63)
status.BackgroundColor3 = COLORS.panel
status.Text = "● جارٍ الاتصال بالخادم..."
status.TextColor3 = COLORS.muted
status.TextSize = 12
status.TextWrapped = true
status.Font = Enum.Font.GothamBold
status.Parent = menu
corner(status, 8)

local sections = Instance.new("ScrollingFrame")
sections.Name = "Sections"
sections.Position = UDim2.fromOffset(15, 115)
sections.Size = UDim2.new(1, -30, 1, -130)
sections.BackgroundTransparency = 1
sections.BorderSizePixel = 0
sections.ScrollBarThickness = 4
sections.ScrollBarImageColor3 = COLORS.gold
sections.AutomaticCanvasSize = Enum.AutomaticSize.Y
sections.CanvasSize = UDim2.new()
sections.Parent = menu

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = sections

local function makeCard(heading, detail, height)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -5, 0, height)
	card.BackgroundColor3 = COLORS.card
	card.Parent = sections
	corner(card, 9)
	stroke(card, COLORS.green, 1)

	local headingLabel = Instance.new("TextLabel")
	headingLabel.Size = UDim2.new(1, -20, 0, 23)
	headingLabel.Position = UDim2.fromOffset(10, 7)
	headingLabel.BackgroundTransparency = 1
	headingLabel.Text = heading
	headingLabel.TextColor3 = COLORS.gold
	headingLabel.TextSize = 13
	headingLabel.Font = Enum.Font.GothamBold
	headingLabel.TextXAlignment = Enum.TextXAlignment.Right
	headingLabel.Parent = card

	local detailLabel = Instance.new("TextLabel")
	detailLabel.Size = UDim2.new(1, -20, 0, height - 38)
	detailLabel.Position = UDim2.fromOffset(10, 31)
	detailLabel.BackgroundTransparency = 1
	detailLabel.Text = detail
	detailLabel.TextColor3 = COLORS.muted
	detailLabel.TextSize = 11
	detailLabel.TextWrapped = true
	detailLabel.Font = Enum.Font.Gotham
	detailLabel.TextXAlignment = Enum.TextXAlignment.Right
	detailLabel.TextYAlignment = Enum.TextYAlignment.Top
	detailLabel.Parent = card
	return card
end

local aiCard = makeCard(
	"إدارة NPC",
	"يتحرك إلى المتجر، يفحص خطة القاعدة، ثم ينفذ الشراء والوضع من الخادم عند توفر الرصيد.",
	88
)

local toggleAI = Instance.new("TextButton")
toggleAI.Name = "ToggleAI"
toggleAI.Size = UDim2.new(1, -20, 0, 34)
toggleAI.Position = UDim2.new(0, 10, 1, -42)
toggleAI.BackgroundColor3 = COLORS.green
toggleAI.Text = "جارٍ الاتصال بالخادم..."
toggleAI.TextColor3 = COLORS.text
toggleAI.TextSize = 12
toggleAI.Font = Enum.Font.GothamBold
toggleAI.Active = false
toggleAI.Parent = aiCard
corner(toggleAI, 7)

makeCard(
	"المتجر والشراء",
	"الشراء يتحقق منه الخادم ويستخدم الرصيد الحالي. لا يتم النقر آلياً على واجهة SHOP أو REQUISITION.",
	78
)
makeCard(
	"تنظيم القاعدة",
	"يضع NPC المباني في BuildSlots الفارغة وفق الخطة المحددة في سكربت الخادم.",
	72
)
makeCard(
	"الرصيد",
	"دخل الأموال يبقى تابعاً لنظام لعبتك الحالي؛ لا يغيّر هذا LocalScript الرصيد.",
	68
)

local requestedRunning = false
local requestPending = false
local serverReady = false

toggleAI.Activated:Connect(function()
	if requestPending or not serverReady then
		return
	end

	requestPending = true
	toggleAI.Active = false
	status.Text = "جارٍ إرسال الطلب إلى الخادم..."

	if requestedRunning then
		controlEvent:FireServer("Stop")
	else
		controlEvent:FireServer("Start")
	end
end)

controlEvent.OnClientEvent:Connect(function(kind, message, isRunning)
	if kind ~= "Status" then
		return
	end

	requestPending = false
	serverReady = true
	toggleAI.Active = true
	status.Text = "● " .. tostring(message)
	status.TextColor3 = isRunning and COLORS.green or COLORS.muted
	requestedRunning = isRunning == true
	toggleAI.Text = requestedRunning and "إيقاف المساعد" or "تشغيل المساعد"
	toggleAI.BackgroundColor3 = requestedRunning and COLORS.red or COLORS.green
end)

controlEvent:FireServer("Hello")

floating.Activated:Connect(function()
	menu.Visible = not menu.Visible
end)

closeButton.Activated:Connect(function()
	menu.Visible = false
end)

local dragging = false
local moved = false
local pressInput
local dragInput
local dragStart
local startPosition

floating.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch
		or input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		moved = false
		pressInput = input
		dragStart = input.Position
		startPosition = floating.Position
	end
end)

floating.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch
		or input.UserInputType == Enum.UserInputType.MouseMovement then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if not dragging then
		return
	end
	if input ~= dragInput and input.UserInputType ~= Enum.UserInputType.MouseMovement then
		return
	end

	local delta = input.Position - dragStart
	if delta.Magnitude > 8 then
		moved = true
	end
	if moved then
		local viewport = gui.AbsoluteSize
		local buttonSize = floating.AbsoluteSize
		local x = math.clamp(startPosition.X.Offset + delta.X, 0, viewport.X - buttonSize.X)
		local y = math.clamp(
			viewport.Y * startPosition.Y.Scale + startPosition.Y.Offset + delta.Y,
			0,
			viewport.Y - buttonSize.Y
		)
		floating.Position = UDim2.fromOffset(x, y)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	local released = input == pressInput
		or (pressInput
			and pressInput.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputType == Enum.UserInputType.MouseButton1)

	if dragging and released then
		dragging = false
		if not moved then
			menu.Visible = not menu.Visible
		end
		pressInput = nil
	end
end)

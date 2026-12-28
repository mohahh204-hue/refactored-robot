--================================================
-- PROJECT INTERCEPT AI V4.2
-- PRESENTATION DEMO ONLY
-- All movement, purchases, inventory, and funds below are simulated in this UI.
-- No character control, game remotes, or real transactions are performed.
--================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local PathfindingService = game:GetService("PathfindingService")

local player = Players.LocalPlayer

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local previousGui = playerGui:FindFirstChild("ProjectInterceptAI")
if previousGui then
	previousGui:Destroy()
end

local COLORS = {
	GOLD = Color3.fromRGB(225, 185, 85),
	DARK = Color3.fromRGB(13, 19, 16),
	PANEL = Color3.fromRGB(23, 32, 26),
	GREEN = Color3.fromRGB(39, 105, 65),
	RED = Color3.fromRGB(145, 53, 48),
	WHITE = Color3.fromRGB(235, 240, 235),
	MUTED = Color3.fromRGB(145, 160, 148),
}

local function addCorner(object, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = object
end

local function addStroke(object, color, thickness)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness or 1
	stroke.Parent = object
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
floating.BackgroundColor3 = COLORS.PANEL
floating.Text = "AI"
floating.TextColor3 = COLORS.GOLD
floating.TextSize = 22
floating.Font = Enum.Font.GothamBold
floating.Active = true
floating.Parent = gui
addCorner(floating, 29)
addStroke(floating, COLORS.GOLD, 2)

local menu = Instance.new("Frame")
menu.Name = "MainMenu"
menu.AnchorPoint = Vector2.new(0.5, 0.5)
menu.Position = UDim2.fromScale(0.5, 0.5)
menu.Size = UDim2.new(0.9, 0, 0.82, 0)
menu.BackgroundColor3 = COLORS.DARK
menu.Visible = false
menu.Parent = gui
addCorner(menu, 14)
addStroke(menu, COLORS.GOLD, 1.5)

local sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MinSize = Vector2.new(300, 390)
sizeConstraint.MaxSize = Vector2.new(460, 620)
sizeConstraint.Parent = menu

local header = Instance.new("TextLabel")
header.Size = UDim2.new(1, -60, 0, 34)
header.Position = UDim2.fromOffset(15, 8)
header.BackgroundTransparency = 1
header.Text = "PROJECT INTERCEPT AI"
header.TextColor3 = COLORS.GOLD
header.TextSize = 17
header.Font = Enum.Font.GothamBold
header.TextXAlignment = Enum.TextXAlignment.Left
header.Parent = menu

local watermark = Instance.new("TextLabel")
watermark.Size = UDim2.new(1, -60, 0, 18)
watermark.Position = UDim2.fromOffset(15, 39)
watermark.BackgroundTransparency = 1
watermark.Text = "DEMO SIMULATION • NO LIVE GAME ACTIONS"
watermark.TextColor3 = COLORS.MUTED
watermark.TextSize = 9
watermark.Font = Enum.Font.Gotham
watermark.TextXAlignment = Enum.TextXAlignment.Left
watermark.Parent = menu

local closeButton = Instance.new("TextButton")
closeButton.Name = "Close"
closeButton.Size = UDim2.fromOffset(34, 34)
closeButton.Position = UDim2.new(1, -46, 0, 10)
closeButton.BackgroundColor3 = COLORS.RED
closeButton.Text = "X"
closeButton.TextColor3 = COLORS.WHITE
closeButton.TextSize = 16
closeButton.Font = Enum.Font.GothamBold
closeButton.Parent = menu
addCorner(closeButton, 8)

local status = Instance.new("TextLabel")
status.Name = "Status"
status.Size = UDim2.new(1, -30, 0, 38)
status.Position = UDim2.fromOffset(15, 64)
status.BackgroundColor3 = COLORS.PANEL
status.Text = "● DEMO READY — محاكاة محلية فقط"
status.TextColor3 = COLORS.MUTED
status.TextSize = 11
status.TextWrapped = true
status.Font = Enum.Font.GothamBold
status.Parent = menu
addCorner(status, 8)

local funds = 6248354
local nuclearCount = 2
local demoRunning = false
local activeTween

local content = Instance.new("ScrollingFrame")
content.Name = "DemoSections"
content.Position = UDim2.fromOffset(15, 111)
content.Size = UDim2.new(1, -30, 1, -126)
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ScrollBarThickness = 4
content.ScrollBarImageColor3 = COLORS.GOLD
content.AutomaticCanvasSize = Enum.AutomaticSize.Y
content.CanvasSize = UDim2.new()
content.Parent = menu

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 8)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = content

local function makeCard(titleText, height)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -5, 0, height)
	card.BackgroundColor3 = COLORS.PANEL
	card.Parent = content
	addCorner(card, 9)
	addStroke(card, COLORS.GREEN, 1)

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -20, 0, 22)
	title.Position = UDim2.fromOffset(10, 7)
	title.BackgroundTransparency = 1
	title.Text = titleText
	title.TextColor3 = COLORS.GOLD
	title.TextSize = 13
	title.Font = Enum.Font.GothamBold
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = card
	return card
end

local function makeButton(parent, buttonText, position, size, color)
	local button = Instance.new("TextButton")
	button.Size = size
	button.Position = position
	button.BackgroundColor3 = color
	button.Text = buttonText
	button.TextColor3 = COLORS.WHITE
	button.TextSize = 11
	button.Font = Enum.Font.GothamBold
	button.Parent = parent
	addCorner(button, 7)
	return button
end

local movementCard = makeCard("MOVEMENT — CHARACTER", 120)
local track = Instance.new("Frame")
track.Size = UDim2.new(1, -24, 0, 18)
track.Position = UDim2.fromOffset(12, 35)
track.BackgroundColor3 = COLORS.DARK
track.Parent = movementCard
addCorner(track, 9)

local marker = Instance.new("Frame")
marker.Size = UDim2.fromOffset(14, 14)
marker.Position = UDim2.new(0, 2, 0.5, -7)
marker.BackgroundColor3 = COLORS.GOLD
marker.Parent = track
addCorner(marker, 7)

local movementNote = Instance.new("TextLabel")
movementNote.Size = UDim2.new(1, -24, 0, 18)
movementNote.Position = UDim2.fromOffset(12, 57)
movementNote.BackgroundTransparency = 1
movementNote.Text = "تشغيل هذا الزر يحرك شخصيتك المحلية داخل التجربة."
movementNote.TextColor3 = COLORS.MUTED
movementNote.TextSize = 9
movementNote.TextWrapped = true
movementNote.Font = Enum.Font.Gotham
movementNote.Parent = movementCard

local movementButton = makeButton(
	movementCard,
	"بدء محاكاة الحركة",
	UDim2.fromOffset(12, 82),
	UDim2.new(1, -24, 0, 28),
	COLORS.GREEN
)

local nuclearCard = makeCard("NUCLEAR POWER PLANT — DEMO", 125)
local nuclearInfo = Instance.new("TextLabel")
nuclearInfo.Size = UDim2.new(1, -24, 0, 34)
nuclearInfo.Position = UDim2.fromOffset(12, 32)
nuclearInfo.BackgroundTransparency = 1
nuclearInfo.TextColor3 = COLORS.WHITE
nuclearInfo.TextSize = 11
nuclearInfo.Font = Enum.Font.Gotham
nuclearInfo.TextXAlignment = Enum.TextXAlignment.Left
nuclearInfo.Parent = nuclearCard

local function refreshDemoNumbers()
	local price = 4000000 * (2 ^ math.max(0, nuclearCount - 2))
	nuclearInfo.Text = string.format(
		"الرصيد التجريبي: $%s\nالمحطات التجريبية: %d  •  السعر التالي: $%s",
		string.format("%.0f", funds),
		nuclearCount,
		string.format("%.0f", price)
	)
end

local purchaseButton = makeButton(
	nuclearCard,
	"محاكاة شراء (تجريبي فقط)",
	UDim2.fromOffset(12, 79),
	UDim2.new(1, -24, 0, 30),
	COLORS.GREEN
)

local defenseCard = makeCard("DEFENSE — DEMO", 88)
local defenseNote = Instance.new("TextLabel")
defenseNote.Size = UDim2.new(1, -24, 0, 22)
defenseNote.Position = UDim2.fromOffset(12, 31)
defenseNote.BackgroundTransparency = 1
defenseNote.Text = "التعبئة والمخزون هنا قيم توضيحية فقط."
defenseNote.TextColor3 = COLORS.MUTED
defenseNote.TextSize = 10
defenseNote.TextXAlignment = Enum.TextXAlignment.Left
defenseNote.Parent = defenseCard

local ammoCount = 0
local ammoButton = makeButton(
	defenseCard,
	"محاكاة تعبئة المخزون: 0",
	UDim2.fromOffset(12, 57),
	UDim2.new(1, -24, 0, 24),
	COLORS.GREEN
)

local budgetCard = makeCard("BASE & BUDGET — DEMO", 65)
local budgetNote = Instance.new("TextLabel")
budgetNote.Size = UDim2.new(1, -24, 0, 24)
budgetNote.Position = UDim2.fromOffset(12, 31)
budgetNote.BackgroundTransparency = 1
budgetNote.Text = "لا يتم بناء القاعدة أو قراءة/تغيير رصيد اللعبة."
budgetNote.TextColor3 = COLORS.MUTED
budgetNote.TextSize = 10
budgetNote.TextWrapped = true
budgetNote.TextXAlignment = Enum.TextXAlignment.Left
budgetNote.Parent = budgetCard

refreshDemoNumbers()

movementButton.Activated:Connect(function()
	demoRunning = not demoRunning
	if demoRunning then
		movementButton.Text = "إيقاف حركة الشخصية"
		status.Text = "● CHARACTER ACTIVE — تتحرك شخصيتك"
		status.TextColor3 = COLORS.GREEN
		task.spawn(function()
			while demoRunning do
				activeTween = TweenService:Create(
					marker,
					TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					{ Position = UDim2.new(1, -16, 0.5, -7) }
				)
				activeTween:Play()
				activeTween.Completed:Wait()
				if not demoRunning then break end

				activeTween = TweenService:Create(
					marker,
					TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					{ Position = UDim2.new(0, 2, 0.5, -7) }
				)
				activeTween:Play()
				activeTween.Completed:Wait()
			end
		end)
		task.spawn(function()
			local waypointIndex = 1
			while demoRunning do
				local character = player.Character or player.CharacterAdded:Wait()
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				local root = character:FindFirstChild("HumanoidRootPart")

				if humanoid and root and humanoid.Health > 0 then
					local waypointsFolder = workspace:FindFirstChild("AIWaypoints")
					local targets = {}

					if waypointsFolder then
						local waypointParts = {}
						for _, waypoint in ipairs(waypointsFolder:GetChildren()) do
							if waypoint:IsA("BasePart") then
								table.insert(waypointParts, waypoint)
							end
						end
						table.sort(waypointParts, function(a, b)
							return a.Name < b.Name
						end)
						for _, waypoint in ipairs(waypointParts) do
							table.insert(targets, waypoint.Position)
						end
					end

					if #targets == 0 then
						targets = {
							root.Position + root.CFrame.LookVector * 18,
							root.Position + root.CFrame.RightVector * 18,
							root.Position - root.CFrame.LookVector * 18,
							root.Position - root.CFrame.RightVector * 18,
						}
					end

					if #targets > 0 then
						local target = targets[((waypointIndex - 1) % #targets) + 1]
						waypointIndex += 1

						local path = PathfindingService:CreatePath({
							AgentRadius = 2,
							AgentHeight = 5,
							AgentCanJump = true,
						})
						path:ComputeAsync(root.Position, target)

						if path.Status == Enum.PathStatus.Success then
							for _, waypoint in ipairs(path:GetWaypoints()) do
								if not demoRunning then break end
								humanoid:MoveTo(waypoint.Position)
								if waypoint.Action == Enum.PathWaypointAction.Jump then
									humanoid.Jump = true
								end
								task.wait(0.25)
							end
							task.wait(0.5)
						else
							task.wait(1)
						end
					else
						task.wait(1)
					end
				else
					task.wait(1)
				end
			end
		end)
	else
		if activeTween then activeTween:Cancel() end
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if humanoid and root then
			humanoid:MoveTo(root.Position)
		end
		movementButton.Text = "بدء حركة الشخصية"
		status.Text = "● CHARACTER STOPPED"
		status.TextColor3 = COLORS.MUTED
	end
end)

purchaseButton.Activated:Connect(function()
	local price = 4000000 * (2 ^ math.max(0, nuclearCount - 2))
	if funds < price then
		status.Text = "الرصيد التجريبي لا يكفي — لا توجد عملية شراء حقيقية"
		return
	end
	funds -= price
	nuclearCount += 1
	refreshDemoNumbers()
	status.Text = "تم تحديث أرقام العرض فقط؛ لم يتم شراء شيء في اللعبة."
end)

ammoButton.Activated:Connect(function()
	ammoCount += 1
	ammoButton.Text = "محاكاة تعبئة المخزون: " .. ammoCount
	status.Text = "تم تحديث عداد العرض فقط؛ لم يتم تعبئة دفاعات اللعبة."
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
	if not dragging then return end
	if input ~= dragInput and input.UserInputType ~= Enum.UserInputType.MouseMovement then
		return
	end

	local delta = input.Position - dragStart
	if delta.Magnitude > 8 then moved = true end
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

print("PROJECT INTERCEPT AI V4.2 DEMO LOADED — UI SIMULATION ONLY")

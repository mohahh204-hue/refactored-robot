-- PROJECT INTERCEPT AI V2
-- Military Mobile Interface
-- UI prototype

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local Old = PlayerGui:FindFirstChild("InterceptV2")
if Old then Old:Destroy() end

local GUI = Instance.new("ScreenGui")
GUI.Name = "InterceptV2"
GUI.ResetOnSpawn = false
GUI.DisplayOrder = 999
GUI.Parent = PlayerGui

local COLORS = {
    bg = Color3.fromRGB(12, 17, 15),
    panel = Color3.fromRGB(23, 32, 27),
    green = Color3.fromRGB(76, 145, 91),
    gold = Color3.fromRGB(207, 170, 75),
    white = Color3.fromRGB(235, 240, 235),
    red = Color3.fromRGB(180, 65, 65)
}

local function Round(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

local function Stroke(obj, color)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = 1.5
    s.Parent = obj
end

-- Floating AI Button

local Toggle = Instance.new("TextButton")
Toggle.Size = UDim2.fromOffset(58, 58)
Toggle.Position = UDim2.new(0, 20, 0.5, -29)
Toggle.BackgroundColor3 = COLORS.panel
Toggle.Text = "AI"
Toggle.TextColor3 = COLORS.gold
Toggle.TextSize = 22
Toggle.Font = Enum.Font.GothamBold
Toggle.Parent = GUI
Round(Toggle, 50)
Stroke(Toggle, COLORS.gold)

-- Main Window

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(320, 390)
Main.Position = UDim2.new(0.5, -160, 0.5, -195)
Main.BackgroundColor3 = COLORS.bg
Main.Visible = false
Main.Parent = GUI
Round(Main, 12)
Stroke(Main, COLORS.green)

local Header = Instance.new("TextLabel")
Header.Size = UDim2.new(1, -45, 0, 55)
Header.Position = UDim2.fromOffset(12, 0)
Header.BackgroundTransparency = 1
Header.Text = "PROJECT INTERCEPT"
Header.TextColor3 = COLORS.gold
Header.TextSize = 19
Header.Font = Enum.Font.GothamBold
Header.TextXAlignment = Enum.TextXAlignment.Left
Header.Parent = Main

local Close = Instance.new("TextButton")
Close.Size = UDim2.fromOffset(35, 35)
Close.Position = UDim2.new(1, -42, 0, 10)
Close.Text = "X"
Close.TextColor3 = COLORS.white
Close.BackgroundColor3 = COLORS.red
Close.Font = Enum.Font.GothamBold
Close.Parent = Main
Round(Close, 8)

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -24, 0, 35)
Status.Position = UDim2.fromOffset(12, 57)
Status.BackgroundColor3 = COLORS.panel
Status.Text = "● النظام جاهز"
Status.TextColor3 = COLORS.green
Status.Font = Enum.Font.GothamBold
Status.TextSize = 14
Status.Parent = Main
Round(Status, 7)

local Sections = {
    "🤖 تشغيل المساعد",
    "🚀 إدارة الصواريخ",
    "🛡️ الدفاع الجوي",
    "🏗️ تنظيم القاعدة",
    "💰 إدارة الميزانية",
    "⚙️ الإعدادات"
}

local function CreateButton(text, y)
    local B = Instance.new("TextButton")
    B.Size = UDim2.new(1, -24, 0, 43)
    B.Position = UDim2.fromOffset(12, y)
    B.BackgroundColor3 = COLORS.panel
    B.Text = text
    B.TextColor3 = COLORS.white
    B.TextSize = 15
    B.Font = Enum.Font.GothamBold
    B.Parent = Main
    Round(B, 8)
    Stroke(B, COLORS.green)
    return B
end

for i, name in ipairs(Sections) do
    local Button = CreateButton(name, 105 + (i - 1) * 48)

    Button.Activated:Connect(function()
        Status.Text = "● تم اختيار: " .. name
    end)
end

Toggle.Activated:Connect(function()
    Main.Visible = not Main.Visible
end)

Close.Activated:Connect(function()
    Main.Visible = false
end)

-- Drag floating button

local dragging = false
local dragStart
local startPos

Toggle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = Toggle.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement
    ) then
        local delta = input.Position - dragStart
        Toggle.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

print("PROJECT INTERCEPT AI V2 LOADED")

-- ServerScriptService/BaseQuartermaster.server.lua
-- Server-authoritative automatic purchasing for your own Roblox experience.
-- Purchases are stored in Player.QuartermasterInventory; nothing is built or placed.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local CURRENCY_NAME = "Cash"
local INVENTORY_NAME = "QuartermasterInventory"
local ITEM_TEMPLATES = ServerStorage:WaitForChild("ShopItems")

-- Configure exact model names, targets, prices, and purchase prerequisites here.
local CATALOG = {
	{
		name = "OilRig",
		target = 2,
		basePrice = 3250,
		priceDoubles = false,
		requires = {},
	},
	{
		name = "NuclearPowerPlant",
		target = 1,
		basePrice = 4000000,
		priceDoubles = true,
		requires = { OilRig = 2 },
	},
}

local controlEvent = ReplicatedStorage:FindFirstChild("QuartermasterControl")
if controlEvent and not controlEvent:IsA("RemoteEvent") then
	error("ReplicatedStorage.QuartermasterControl must be a RemoteEvent")
end
if not controlEvent then
	controlEvent = Instance.new("RemoteEvent")
	controlEvent.Name = "QuartermasterControl"
	controlEvent.Parent = ReplicatedStorage
end

local agents = {}
local lastRequestAt = {}

local function sendStatus(player, message, isRunning)
	if player.Parent == Players then
		controlEvent:FireClient(player, "Status", message, isRunning)
	end
end

local function getCurrency(player)
	local leaderstats = player:FindFirstChild("leaderstats")
	local currency = leaderstats and leaderstats:FindFirstChild(CURRENCY_NAME)
	if currency and (currency:IsA("IntValue") or currency:IsA("NumberValue")) then
		return currency
	end
	return nil
end

local function getInventory(player)
	local inventory = player:FindFirstChild(INVENTORY_NAME)
	if not inventory then
		inventory = Instance.new("Folder")
		inventory.Name = INVENTORY_NAME
		inventory.Parent = player
	end
	return inventory
end

local function countOwned(inventory, itemName)
	local count = 0
	for _, item in ipairs(inventory:GetChildren()) do
		if item:GetAttribute("ItemType") == itemName then
			count += 1
		end
	end
	return count
end

local function getNextPurchase(inventory)
	for _, item in ipairs(CATALOG) do
		if countOwned(inventory, item.name) < item.target then
			local requirementsMet = true
			for requiredName, requiredCount in pairs(item.requires) do
				if countOwned(inventory, requiredName) < requiredCount then
					requirementsMet = false
					break
				end
			end
			if requirementsMet then
				return item
			end
		end
	end
	return nil
end

local function stopAgent(player, state, message)
	state.active = false
	if agents[player] == state then
		agents[player] = nil
	end
	sendStatus(player, message, false)
end

local function runPurchases(player, state)
	local inventory = getInventory(player)

	while state.active and player.Parent == Players do
		local currency = getCurrency(player)
		if not currency then
			stopAgent(player, state, "لم يتم العثور على leaderstats.Cash")
			warn("Quartermaster: expected player.leaderstats." .. CURRENCY_NAME)
			return
		end

		local item = getNextPurchase(inventory)
		if not item then
			sendStatus(player, "اكتملت قائمة الشراء المحددة", true)
			task.wait(10)
			continue
		end

		local template = ITEM_TEMPLATES:FindFirstChild(item.name)
		if not template or not template:IsA("Model") then
			stopAgent(player, state, "نموذج غير موجود في ServerStorage.ShopItems: " .. item.name)
			warn("Quartermaster: missing Model ServerStorage.ShopItems." .. item.name)
			return
		end

		local owned = countOwned(inventory, item.name)
		local price = item.basePrice
		if item.priceDoubles then
			price *= 2 ^ owned
		end

		if currency.Value < price then
			sendStatus(player, "ينتظر الرصيد الكافي لشراء " .. item.name, true)
			task.wait(5)
			continue
		end

		-- No yielding between the final balance check, deduction, and inventory grant.
		local purchasedItem = template:Clone()
		purchasedItem.Name = item.name
		purchasedItem:SetAttribute("ItemType", item.name)
		purchasedItem:SetAttribute("PurchasePrice", price)
		purchasedItem:SetAttribute("OwnerUserId", player.UserId)
		purchasedItem.Parent = inventory
		currency.Value -= price

		sendStatus(
			player,
			string.format("تم شراء %s مقابل $%s وإضافته للمخزون", item.name, string.format("%.0f", price)),
			true
		)
		task.wait(1)
	end

	if agents[player] == state then
		stopAgent(player, state, "توقف الشراء التلقائي")
	end
end

controlEvent.OnServerEvent:Connect(function(player, action)
	if action ~= "Hello" and action ~= "Start" and action ~= "Stop" then
		return
	end

	local now = os.clock()
	if lastRequestAt[player] and now - lastRequestAt[player] < 0.5 then
		local currentState = agents[player]
		sendStatus(
			player,
			"انتظر لحظة قبل إرسال طلب جديد",
			currentState ~= nil and currentState.active
		)
		return
	end
	lastRequestAt[player] = now

	if action == "Hello" then
		sendStatus(player, "نظام الشراء الخادمي جاهز", agents[player] ~= nil)
		return
	end

	if action == "Start" then
		local currentState = agents[player]
		if currentState then
			local message = currentState.active
				and "الشراء التلقائي يعمل بالفعل"
				or "جارٍ إيقاف العملية السابقة؛ أعد المحاولة بعد لحظات"
			sendStatus(player, message, currentState.active)
			return
		end

		local state = { active = true }
		agents[player] = state
		task.spawn(runPurchases, player, state)
		return
	end

	local state = agents[player]
	if state then
		state.active = false
		sendStatus(player, "تم طلب إيقاف الشراء التلقائي", false)
	else
		sendStatus(player, "الشراء التلقائي متوقف", false)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	local state = agents[player]
	if state then
		state.active = false
		agents[player] = nil
	end
	lastRequestAt[player] = nil
end)

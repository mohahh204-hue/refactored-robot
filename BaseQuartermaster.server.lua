-- ServerScriptService/BaseQuartermaster.server.lua
-- Server-authoritative NPC purchasing and base placement for your own experience.

local Players = game:GetService("Players")
local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local controlEvent = ReplicatedStorage:FindFirstChild("QuartermasterControl")
if controlEvent and not controlEvent:IsA("RemoteEvent") then
	error("ReplicatedStorage.QuartermasterControl must be a RemoteEvent")
end
if not controlEvent then
	controlEvent = Instance.new("RemoteEvent")
	controlEvent.Name = "QuartermasterControl"
	controlEvent.Parent = ReplicatedStorage
end

local SHOP_DESTINATION = Workspace:WaitForChild("ArmyShopDestination")
local BASES = Workspace:WaitForChild("BasePlots")
local NPC_TEMPLATE = ServerStorage:WaitForChild("QuartermasterRig")
local SHOP_ITEMS = ServerStorage:WaitForChild("ShopItems")
local CURRENCY_NAME = "Cash"

-- Use exact names of Models stored in ServerStorage/ShopItems.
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

local inventoryRoot = ServerStorage:FindFirstChild("QuartermasterInventory")
if not inventoryRoot then
	inventoryRoot = Instance.new("Folder")
	inventoryRoot.Name = "QuartermasterInventory"
	inventoryRoot.Parent = ServerStorage
end

local agents = {}
local lastRequestAt = {}

local function sendStatus(player, message, isRunning)
	if player.Parent == Players then
		controlEvent:FireClient(player, "Status", message, isRunning)
	end
end

local function getPlacedFolder(base)
	local placed = base:FindFirstChild("Placed")
	if not placed then
		placed = Instance.new("Folder")
		placed.Name = "Placed"
		placed.Parent = base
	end
	return placed
end

local function countPlaced(placed, itemName)
	local count = 0
	for _, object in ipairs(placed:GetChildren()) do
		if object:GetAttribute("ItemType") == itemName or object.Name == itemName then
			count += 1
		end
	end
	return count
end

local function nextRequiredItem(placed)
	for _, item in ipairs(CATALOG) do
		if countPlaced(placed, item.name) < item.target then
			local requirementsMet = true
			for requiredName, requiredCount in pairs(item.requires) do
				if countPlaced(placed, requiredName) < requiredCount then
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

local function findFreeSlot(base, placed)
	local slotsFolder = base:FindFirstChild("BuildSlots")
	if not slotsFolder then
		return nil
	end

	local slots = {}
	for _, object in ipairs(slotsFolder:GetChildren()) do
		if object:IsA("BasePart") then
			table.insert(slots, object)
		end
	end
	table.sort(slots, function(a, b)
		return a.Name < b.Name
	end)

	for _, slot in ipairs(slots) do
		local occupied = slot:GetAttribute("Occupied") == true
		for _, placedObject in ipairs(placed:GetChildren()) do
			if placedObject:GetAttribute("BuildSlot") == slot.Name then
				occupied = true
				break
			end
		end
		if not occupied then
			return slot
		end
	end
	return nil
end

local function moveTo(state, humanoid, root, destination)
	local path = PathfindingService:CreatePath({
		AgentRadius = 2,
		AgentHeight = 5,
		AgentCanJump = true,
	})
	path:ComputeAsync(root.Position, destination)
	if path.Status ~= Enum.PathStatus.Success then
		return false
	end

	for _, waypoint in ipairs(path:GetWaypoints()) do
		if not state.active or humanoid.Health <= 0 then
			return false
		end
		if waypoint.Action == Enum.PathWaypointAction.Jump then
			humanoid.Jump = true
		end
		humanoid:MoveTo(waypoint.Position)
		if not humanoid.MoveToFinished:Wait() then
			return false
		end
	end
	return state.active
end

local function finishAgent(player, state, message)
	state.active = false
	if state.npc and state.npc.Parent then
		state.npc:Destroy()
	end
	if agents[player] == state then
		agents[player] = nil
	end
	sendStatus(player, message, false)
end

local function runAgent(player, state)
	local base = BASES:WaitForChild(tostring(player.UserId), 30)
	local leaderstats = player:WaitForChild("leaderstats", 30)
	local currency = leaderstats and leaderstats:WaitForChild(CURRENCY_NAME, 30)

	if not state.active then
		finishAgent(player, state, "تم إيقاف المساعد")
		return
	end
	if not base then
		finishAgent(player, state, "لم يتم العثور على قاعدة اللاعب")
		warn("BaseQuartermaster: missing BasePlots/" .. player.UserId)
		return
	end

	local spawnPart = base:FindFirstChild("NPCSpawn")
	local slotsFolder = base:FindFirstChild("BuildSlots")
	if not spawnPart or not spawnPart:IsA("BasePart") or not slotsFolder then
		finishAgent(player, state, "إعداد قاعدة اللاعب غير مكتمل")
		warn("BaseQuartermaster: base needs NPCSpawn and BuildSlots")
		return
	end
	if not currency or not (currency:IsA("IntValue") or currency:IsA("NumberValue")) then
		finishAgent(player, state, "قيمة الرصيد غير متاحة")
		warn("BaseQuartermaster: expected leaderstats." .. CURRENCY_NAME)
		return
	end
	if not NPC_TEMPLATE:IsA("Model") then
		finishAgent(player, state, "QuartermasterRig يجب أن يكون Model")
		return
	end

	local placed = getPlacedFolder(base)
	local npc = NPC_TEMPLATE:Clone()
	npc.Name = "Quartermaster_" .. player.UserId
	npc:SetAttribute("OwnerUserId", player.UserId)
	npc.Parent = Workspace
	npc:PivotTo(spawnPart.CFrame)
	state.npc = npc

	local humanoid = npc:FindFirstChildOfClass("Humanoid")
	local root = npc:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root then
		finishAgent(player, state, "NPC يحتاج Humanoid وHumanoidRootPart")
		warn("BaseQuartermaster: QuartermasterRig is missing Humanoid or HumanoidRootPart")
		return
	end

	local inventoryFolder = inventoryRoot:FindFirstChild(tostring(player.UserId))
	if not inventoryFolder then
		inventoryFolder = Instance.new("Folder")
		inventoryFolder.Name = tostring(player.UserId)
		inventoryFolder.Parent = inventoryRoot
	end
	state.inventoryFolder = inventoryFolder

	sendStatus(player, "بدأ NPC فحص خطة القاعدة", true)
	while state.active and player.Parent == Players do
		local item = nextRequiredItem(placed)
		if not item then
			npc:SetAttribute("AIState", "Base plan complete")
			sendStatus(player, "اكتملت الخطة المحددة للقاعدة", true)
			task.wait(10)
			continue
		end

		local slot = findFreeSlot(base, placed)
		if not slot then
			npc:SetAttribute("AIState", "No free build slots")
			sendStatus(player, "لا توجد BuildSlots فارغة", true)
			task.wait(10)
			continue
		end

		local template = SHOP_ITEMS:FindFirstChild(item.name)
		if not template or not template:IsA("Model") then
			npc:SetAttribute("AIState", "Missing shop item")
			sendStatus(player, "نموذج غير موجود في ShopItems: " .. item.name, true)
			warn("BaseQuartermaster: missing ServerStorage.ShopItems." .. item.name)
			task.wait(10)
			continue
		end

		local owned = countPlaced(placed, item.name)
		local price = item.basePrice
		if item.priceDoubles then
			price *= 2 ^ owned
		end

		local purchasedModel = inventoryFolder:FindFirstChild(item.name)
		if not purchasedModel and currency.Value < price then
			npc:SetAttribute("AIState", "Waiting for funds")
			sendStatus(player, "ينتظر الرصيد الكافي للعنصر: " .. item.name, true)
			task.wait(10)
			continue
		end

		npc:SetAttribute("AIState", "Moving to shop")
		sendStatus(player, "يتجه إلى المتجر لشراء: " .. item.name, true)
		if not moveTo(state, humanoid, root, SHOP_DESTINATION.Position) then
			if state.active then
				sendStatus(player, "تعذر الوصول إلى نقطة المتجر", true)
				task.wait(5)
			end
			continue
		end

		purchasedModel = inventoryFolder:FindFirstChild(item.name)
		if not purchasedModel then
			if currency.Value < price then
				sendStatus(player, "الرصيد لم يعد كافيًا للشراء", true)
				task.wait(5)
				continue
			end
			currency.Value -= price
			purchasedModel = template:Clone()
			purchasedModel.Name = item.name
			purchasedModel.Parent = inventoryFolder
		end

		npc:SetAttribute("AIState", "Returning to base")
		sendStatus(player, "تم الشراء خادميًا؛ يعود NPC إلى القاعدة", true)
		if not moveTo(state, humanoid, root, slot.Position) then
			if state.active then
				sendStatus(player, "تعذر الوصول إلى خانة البناء؛ العنصر محفوظ بالمخزون", true)
				task.wait(5)
			end
			continue
		end

		purchasedModel:SetAttribute("ItemType", item.name)
		purchasedModel:SetAttribute("BuildSlot", slot.Name)
		purchasedModel:SetAttribute("OwnerUserId", player.UserId)
		purchasedModel.Parent = placed
		purchasedModel:PivotTo(slot.CFrame)
		slot:SetAttribute("Occupied", true)
		npc:SetAttribute("AIState", "Placed " .. item.name)
		sendStatus(player, "وُضع المبنى في القاعدة: " .. item.name, true)
		task.wait(2)
	end

	finishAgent(player, state, "توقف المساعد")
end

controlEvent.OnServerEvent:Connect(function(player, action)
	if action ~= "Hello" and action ~= "Start" and action ~= "Stop" then
		return
	end

	local now = os.clock()
	if lastRequestAt[player] and now - lastRequestAt[player] < 0.5 then
		return
	end
	lastRequestAt[player] = now

	if action == "Hello" then
		sendStatus(player, "النظام الخادمي جاهز", agents[player] ~= nil)
		return
	end

	if action == "Start" then
		if agents[player] then
			sendStatus(player, "المساعد يعمل بالفعل", true)
			return
		end

		local state = { active = true }
		agents[player] = state
		task.spawn(runAgent, player, state)
		return
	end

	local state = agents[player]
	if state then
		state.active = false
		if state.npc then
			local humanoid = state.npc:FindFirstChildOfClass("Humanoid")
			local root = state.npc:FindFirstChild("HumanoidRootPart")
			if humanoid and root then
				humanoid:MoveTo(root.Position)
			end
		end
		sendStatus(player, "تم طلب إيقاف المساعد", false)
	else
		sendStatus(player, "المساعد متوقف", false)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	local state = agents[player]
	if state then
		finishAgent(player, state, "غادر اللاعب")
	end
	lastRequestAt[player] = nil
end)

-- Buying, saving and using store items. Real money: change with care.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")
local DataStoreService = game:GetService("DataStoreService")
local MarketplaceService = game:GetService("MarketplaceService")

local Shop = require(ReplicatedStorage.Shared.Shop)
local state = ReplicatedStorage:WaitForChild("State")

local remote = Instance.new("RemoteEvent")
remote.Name = "Store"
remote.Parent = ReplicatedStorage
local consume = Instance.new("BindableEvent")
consume.Name = "ConsumeItem"
consume.Parent = ServerStorage
local flares = Instance.new("Folder")
flares.Name = "Flares"
flares.Parent = workspace

local ok, store = pcall(function() return DataStoreService:GetDataStore("EchoScanShop_v1") end)
if not ok then store = nil end

local bought, used = {}, {} -- per player: paid stock, and uses this round

local function count(player, key)
	return (bought[player] and bought[player][key] or 0)
end

local function show(player, key)
	-- Every crew member gets one free flare a round, so nobody has to pay.
	local free = if key == "flare" and player:GetAttribute("FreeFlare") then 1 else 0
	player:SetAttribute("Item_" .. key, count(player, key) + free)
end

-- All saving is by adding or subtracting, so one server never wipes another's.
local function change(userId, key, amount, receipt)
	if not store then return false end
	local saved = pcall(function()
		store:UpdateAsync("user_" .. userId, function(data)
			data = data or { items = {}, receipts = {} }
			if receipt then
				if table.find(data.receipts, receipt) then return nil end -- already given
				table.insert(data.receipts, receipt)
				while #data.receipts > 100 do table.remove(data.receipts, 1) end
			end
			data.items[key] = math.max(0, (data.items[key] or 0) + amount)
			return data
		end)
	end)
	return saved
end

local function reload(player)
	if not store then return end
	local loaded, data = pcall(function() return store:GetAsync("user_" .. player.UserId) end)
	if loaded and data and bought[player] then
		for key, amount in data.items do bought[player][key] = amount end
	end
end

local function grantPass(player, key)
	player:SetAttribute("Own_" .. key, true)
	if key == "founder" then
		for _, extra in { "moonlit", "sepia", "battery" } do
			player:SetAttribute("Own_" .. extra, true)
		end
	end
end

local function join(player)
	bought[player], used[player] = {}, {}
	reload(player)
	for _, item in Shop.Items do
		if item.kind == "use" then
			show(player, item.key)
		elseif item.id > 0 then
			local asked, owns = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, item.id)
			end)
			if asked and owns then grantPass(player, item.key) end
		end
	end
end
Players.PlayerAdded:Connect(join)
for _, player in Players:GetPlayers() do task.spawn(join, player) end
Players.PlayerRemoving:Connect(function(player) bought[player], used[player] = nil, nil end)

-- Roblox calls this for every purchase. Only say "granted" once it is saved.
MarketplaceService.ProcessReceipt = function(info)
	for _, item in Shop.Items do
		if item.kind == "use" and item.id == info.ProductId then
			if not change(info.PlayerId, item.key, 1, info.PurchaseId) then break end
			local player = Players:GetPlayerByUserId(info.PlayerId)
			if player and bought[player] then
				reload(player)
				show(player, item.key)
			end
			return Enum.ProductPurchaseDecision.PurchaseGranted
		end
	end
	return Enum.ProductPurchaseDecision.NotProcessedYet
end

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
	if not purchased then return end
	for _, item in Shop.Items do
		if item.kind == "pass" and item.id == passId then grantPass(player, item.key) end
	end
end)

local function take(player, key)
	local item = Shop.find(key)
	if not item or not used[player] or (used[player][key] or 0) >= item.perRound then return false end
	if key == "flare" and player:GetAttribute("FreeFlare") then
		player:SetAttribute("FreeFlare", false)
	elseif count(player, key) > 0 then
		bought[player][key] -= 1
		if item.id > 0 then task.spawn(change, player.UserId, key, -1) end
	else
		return false
	end
	used[player][key] = (used[player][key] or 0) + 1
	show(player, key)
	return true
end

-- The main game asks for this when a Stiller grabs someone.
consume.Event:Connect(function(player, key)
	if take(player, key) then player:SetAttribute("Warded", os.clock()) end
end)

local function glow(position, size, colour, range, lifetime)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.Shape = Enum.PartType.Ball
	p.Size = Vector3.new(size, size, size)
	p.Position = position
	p.Color = colour
	p.Material = Enum.Material.Neon
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = colour, range, 2
	light.Parent = p
	p.Parent = flares
	game:GetService("Debris"):AddItem(p, lifetime)
	return p
end

local effects = {
	chalk = function(player, root)
		glow(root.Position - Vector3.new(0, 2.6, 0), 0.6, Color3.fromRGB(190, 225, 200), 5, 180)
	end,
	cell = function(player)
		player:SetAttribute("Refill", (player:GetAttribute("Refill") or 0) + 1)
	end,
	tonic = function(player)
		player:SetAttribute("TonicUntil", workspace:GetServerTimeNow() + Shop.TonicSeconds)
	end,
	flare = function(player, root, look)
		local params = RaycastParams.new()
		params.FilterDescendantsInstances = { player.Character, flares }
		local reach = look * 30
		local hit = workspace:Raycast(root.Position, reach, params)
		local spot = if hit then hit.Position - look * 1.5 else root.Position + reach
		local flare = glow(spot, 1.2, Color3.fromRGB(255, 214, 140), Shop.FlareRadius + 6, Shop.FlareSeconds)
		flare:SetAttribute("Radius", Shop.FlareRadius)
	end,
}

local function buy(player, item)
	if player:GetAttribute("Status") ~= "lobby" then return end -- never during a chase
	if item.kind == "pass" and player:GetAttribute("Own_" .. item.key) then return end
	if item.id > 0 then
		if item.kind == "use" then
			MarketplaceService:PromptProductPurchase(player, item.id)
		else
			MarketplaceService:PromptGamePassPurchase(player, item.id)
		end
	elseif RunService:IsStudio() then
		-- Free test copy. Nothing is saved or charged.
		if item.kind == "use" then
			bought[player][item.key] = count(player, item.key) + 1
			show(player, item.key)
		else
			grantPass(player, item.key)
		end
	end
end

local lastAsk = {}
remote.OnServerEvent:Connect(function(player, action, key, look)
	local now = os.clock()
	if not bought[player] or now - (lastAsk[player] or 0) < 0.3 then return end
	lastAsk[player] = now
	local item = type(key) == "string" and Shop.find(key)
	if not item then return end

	if action == "buy" then
		buy(player, item)
	elseif action == "equip" and (key == "moonlit" or key == "sepia") then
		if player:GetAttribute("Own_" .. key) then
			player:SetAttribute("DotSkin", if player:GetAttribute("DotSkin") == key then "" else key)
		end
	elseif action == "use" and effects[key] and player:GetAttribute("Status") == "free" then
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not root then return end
		if typeof(look) ~= "Vector3" or not (math.abs(look.Magnitude - 1) < 0.05) then
			look = root.CFrame.LookVector
		end
		if take(player, key) then effects[key](player, root, look) end
	end
end)
Players.PlayerRemoving:Connect(function(player) lastAsk[player] = nil end)

state:GetAttributeChangedSignal("Phase"):Connect(function()
	if state:GetAttribute("Phase") ~= "playing" then
		flares:ClearAllChildren()
		return
	end
	task.defer(function()
		for _, player in Players:GetPlayers() do
			if used[player] and player:GetAttribute("Status") ~= "lobby" then
				used[player] = {}
				player:SetAttribute("FreeFlare", true)
				show(player, "flare")
			end
		end
	end)
end)

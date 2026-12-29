-- The store screen (lobby only) and the buttons for using items.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local ProximityPromptService = game:GetService("ProximityPromptService")

local Shop = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Shop"))
local remote = ReplicatedStorage:WaitForChild("Store")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local gui = Instance.new("ScreenGui")
gui.Name = "Store"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function button(parent, text, size)
	local b = Instance.new("TextButton")
	b.Size = size
	b.BackgroundColor3 = Color3.fromRGB(40, 36, 30)
	b.TextColor3 = Color3.fromRGB(236, 226, 200)
	b.Font = Enum.Font.GothamMedium
	b.TextSize = 14
	b.TextWrapped = true
	b.Text = text
	b.Parent = parent
	return b
end

local panel = Instance.new("ScrollingFrame")
panel.AnchorPoint = Vector2.new(1, 0)
panel.Position = UDim2.new(1, -12, 0, 108)
panel.Size = UDim2.new(0.4, 0, 0.66, 0)
panel.BackgroundColor3 = Color3.fromRGB(18, 18, 20)
panel.BackgroundTransparency = 0.15
panel.AutomaticCanvasSize = Enum.AutomaticSize.Y
panel.CanvasSize = UDim2.new()
panel.ScrollBarThickness = 6
panel.Visible = false
panel.Parent = gui
local limit = Instance.new("UISizeConstraint")
limit.MinSize = Vector2.new(250, 0)
limit.MaxSize = Vector2.new(360, 600)
limit.Parent = panel
local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 6)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = panel

local rows, prices = {}, {}
for order, item in Shop.Items do
	local row = button(panel, "", UDim2.new(1, -10, 0, 62))
	row.LayoutOrder = order
	rows[item.key], prices[item.key] = row, item.price
	-- Show the price Roblox will really charge, once the item exists.
	if item.id > 0 then
		task.spawn(function()
			local kind = if item.kind == "use" then Enum.InfoType.Product else Enum.InfoType.GamePass
			local ok, info = pcall(function() return MarketplaceService:GetProductInfo(item.id, kind) end)
			if ok and info.PriceInRobux then prices[item.key] = info.PriceInRobux end
		end)
	end
	row.Activated:Connect(function()
		local skin = item.key == "moonlit" or item.key == "sepia"
		local action = if skin and player:GetAttribute("Own_" .. item.key) then "equip" else "buy"
		remote:FireServer(action, item.key)
	end)
end
-- Walk up to the supply stall to shop; walking away closes it.
local stallPart
ProximityPromptService.PromptTriggered:Connect(function(prompt, who)
	if who == player and prompt.Name == "Shop" then
		stallPart = prompt.Parent
		panel.Visible = not panel.Visible
	end
end)

local function use(key)
	remote:FireServer("use", key, camera.CFrame.LookVector)
end
for _, item in Shop.Items do
	if item.hotkey then
		local name = "Use_" .. item.key
		ContextActionService:BindAction(name, function(_, inputState)
			if inputState == Enum.UserInputState.Begin then use(item.key) end
			return Enum.ContextActionResult.Pass
		end, true, Enum.KeyCode[item.hotkey])
		ContextActionService:SetTitle(name, item.name)
	end
end

local belt = Instance.new("TextLabel")
belt.AnchorPoint = Vector2.new(1, 1)
belt.Position = UDim2.new(1, -12, 1, -90)
belt.Size = UDim2.fromOffset(190, 100)
belt.BackgroundTransparency = 1
belt.TextColor3 = Color3.fromRGB(236, 226, 200)
belt.Font = Enum.Font.GothamMedium
belt.TextSize = 14
belt.TextXAlignment = Enum.TextXAlignment.Right
belt.TextYAlignment = Enum.TextYAlignment.Bottom
belt.Parent = gui

RunService.RenderStepped:Connect(function()
	local lobby = player:GetAttribute("Status") == "lobby"
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local away = not root or not stallPart or (root.Position - stallPart.Position).Magnitude > 16
	if not lobby or away then panel.Visible = false end

	local carried = {}
	for _, item in Shop.Items do
		local have = player:GetAttribute("Item_" .. item.key) or 0
		if item.kind == "use" and have > 0 then
			table.insert(carried, `{item.name} x{have}{if item.hotkey then ` [{item.hotkey}]` else ""}`)
		end
		if panel.Visible then
			local owned = item.kind == "pass" and player:GetAttribute("Own_" .. item.key)
			local tag = if owned then (if player:GetAttribute("DotSkin") == item.key then "IN USE" else "OWNED")
				elseif item.id == 0 and not RunService:IsStudio() then "COMING SOON"
				else `{prices[item.key]} Robux{if item.id == 0 then " (free test)" else ""}`
			local extra = if item.kind == "use" then `  (you have {have})` else ""
			rows[item.key].Text = `{item.name} - {tag}{extra}\n{item.about}`
		end
	end
	belt.Visible = not lobby
	belt.Text = table.concat(carried, "\n")
end)

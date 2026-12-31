-- Your magic bag: three items on the left of the screen. Press 1, 2 or 3, or tap.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Magic = require(Shared.Magic)
local state = ReplicatedStorage:WaitForChild("State")
local remote = ReplicatedStorage:WaitForChild("Magic")
local player = Players.LocalPlayer
local rgb = Color3.fromRGB

local gui = Instance.new("ScreenGui")
gui.Name = "MagicBag"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function make(class, settings)
	local o = Instance.new(class)
	for key, value in settings do o[key] = value end
	o.Parent = gui
	return o
end

local KEYS = { salt = { Enum.KeyCode.One, Enum.KeyCode.DPadLeft }, bell = { Enum.KeyCode.Two, Enum.KeyCode.DPadUp },
	cloak = { Enum.KeyCode.Three, Enum.KeyCode.DPadRight } }
local COLOURS = { salt = rgb(235, 240, 255), bell = rgb(110, 205, 255), cloak = rgb(190, 130, 255) }

local buttons = {}
for i, item in Magic.List do
	local button = make("TextButton", { Position = UDim2.new(0, 12, 0.4, (i - 1) * 50), Size = UDim2.fromOffset(170, 44),
		BackgroundColor3 = rgb(25, 30, 48), TextColor3 = COLOURS[item.key], Font = Enum.Font.GothamBold,
		TextSize = 16, Visible = false })
	Instance.new("UICorner").Parent = button
	button.Activated:Connect(function() remote:FireServer(item.key) end)
	buttons[item.key] = button
end

local words = make("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.62),
	Size = UDim2.fromScale(0.8, 0.06), BackgroundTransparency = 1, TextColor3 = rgb(190, 230, 255),
	TextStrokeTransparency = 0.5, Font = Enum.Font.GothamBold, TextSize = 22, TextWrapped = true, Text = "" })
local message, messageUntil = "", 0
remote.OnClientEvent:Connect(function(text)
	message, messageUntil = text, os.clock() + 3
end)

local function usable()
	local mode = Config.Modes[state:GetAttribute("Mode")]
	local status = player:GetAttribute("Status")
	return mode.Stillers > 0 and state:GetAttribute("Phase") == "playing" and (status == "free" or status == "grabbed")
end

UserInputService.InputBegan:Connect(function(input, typing)
	if typing or not usable() then return end
	for key, codes in KEYS do
		if table.find(codes, input.KeyCode) then remote:FireServer(key) end
	end
end)

game:GetService("RunService").RenderStepped:Connect(function()
	local show = usable()
	local carrying = false
	for i, item in Magic.List do
		local have = player:GetAttribute("Magic_" .. item.key) or 0
		local button = buttons[item.key]
		button.Visible = show
		button.Text = `{i}  {item.name}  x{have}`
		button.TextTransparency = if have > 0 then 0 else 0.6
		if have > 0 then carrying = true end
	end
	words.Text = if show and player:GetAttribute("Status") == "grabbed" and carrying
		then "Use your magic! Press 1, 2 or 3 to break free"
		elseif os.clock() < messageUntil then message
		else ""
end)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")

local Config = require(ReplicatedStorage.Shared.Config)
local Messages = require(ReplicatedStorage.Shared.Messages)

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local state = ReplicatedStorage:WaitForChild("State")
local lookRemote = ReplicatedStorage:WaitForChild("Look")
local struggleRemote = ReplicatedStorage:WaitForChild("Struggle")

local COLORS = {
	wall = Color3.fromRGB(0, 200, 255),
	floor = Color3.fromRGB(40, 80, 160),
	ceiling = Color3.fromRGB(70, 50, 130),
	stiller = Color3.fromRGB(255, 40, 60),
	power = Color3.fromRGB(255, 220, 0),
	exit = Color3.fromRGB(60, 255, 100),
	friend = Color3.fromRGB(255, 150, 40),
}

local dotFolder = Instance.new("Folder")
dotFolder.Name = "Dots"
dotFolder.Parent = workspace

local function newDot()
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Material = Enum.Material.Neon
	p.Size = Vector3.new(0.14, 0.14, 0.14)
	p.Parent = dotFolder
	return p
end

local dots, nextDot = {}, 1
local ghosts = {} -- dots on moving things fade quickly

local function place(position, kind)
	local moving = kind == "stiller" or kind == "friend"
	local dot
	if moving then
		dot = newDot()
		table.insert(ghosts, { dot = dot, expires = os.clock() + 1.2 })
	else
		dot = dots[nextDot]
		if not dot then
			dot = newDot()
			dots[nextDot] = dot
		end
		nextDot = nextDot % Config.MaxDots + 1
	end
	dot.Color = COLORS[kind] or COLORS.wall
	dot.Position = position
end

local function clearDots()
	dotFolder:ClearAllChildren()
	dots, nextDot, ghosts = {}, 1, {}
end

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude

local function ray(spread)
	local direction = (camera.CFrame
		* CFrame.Angles(0, 0, math.random() * math.pi * 2)
		* CFrame.Angles(math.sqrt(math.random()) * spread, 0, 0)).LookVector
	params.FilterDescendantsInstances = { player.Character, dotFolder }
	local hit = workspace:Raycast(camera.CFrame.Position, direction * Config.ScanRange, params)
	if not hit then return end
	local kind = hit.Instance:GetAttribute("ScanKind")
	local model = hit.Instance:FindFirstAncestorOfClass("Model")
	if model and Players:GetPlayerFromCharacter(model) then kind = "friend" end
	place(hit.Position, kind)
end

local scanning = false
ContextActionService:BindAction("Scan", function(_, inputState)
	scanning = inputState == Enum.UserInputState.Begin
end, true, Enum.UserInputType.MouseButton1, Enum.KeyCode.ButtonR2)
ContextActionService:SetTitle("Scan", "Scan")

local sweepReady = 0
ContextActionService:BindAction("Sweep", function(_, inputState)
	if inputState == Enum.UserInputState.Begin and os.clock() > sweepReady then
		sweepReady = os.clock() + 4
		for _ = 1, 450 do ray(math.rad(55)) end
	end
end, true, Enum.KeyCode.Q, Enum.KeyCode.ButtonL2)
ContextActionService:SetTitle("Sweep", "Sweep")

ContextActionService:BindAction("Struggle", function(_, inputState)
	if inputState == Enum.UserInputState.Begin and player:GetAttribute("Status") == "grabbed" then
		struggleRemote:FireServer()
	end
	return Enum.ContextActionResult.Pass
end, true, Enum.KeyCode.Space, Enum.KeyCode.ButtonX)
ContextActionService:SetTitle("Struggle", "Struggle")

local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local blink = Instance.new("Frame")
blink.Size = UDim2.fromScale(1, 1)
blink.BackgroundColor3 = Color3.new(0, 0, 0)
blink.BorderSizePixel = 0
blink.Visible = false
blink.Parent = gui

local function text(y, size)
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0)
	label.Position = UDim2.fromScale(0.5, y)
	label.Size = UDim2.new(0.9, 0, 0, size)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextScaled = true
	label.Font = Enum.Font.GothamMedium
	label.Parent = gui
	return label
end
local top = text(0.08, 24)
local hint = text(0.82, 20)
local crosshair = text(0.49, 16)
crosshair.Text = "+"

state:GetAttributeChangedSignal("Phase"):Connect(function()
	if state:GetAttribute("Phase") == "playing" then clearDots() end
end)

local sendTimer = 0
RunService.RenderStepped:Connect(function(dt)
	local mine = player:GetAttribute("Status")
	player.CameraMode = if mine == "lobby" then Enum.CameraMode.Classic else Enum.CameraMode.LockFirstPerson

	if scanning and mine ~= "lobby" then
		for _ = 1, Config.RaysPerFrame do ray(math.rad(14)) end
	end

	for i = #ghosts, 1, -1 do
		if os.clock() > ghosts[i].expires then
			ghosts[i].dot:Destroy()
			table.remove(ghosts, i)
		end
	end

	sendTimer += dt
	if sendTimer > 0.1 then
		sendTimer = 0
		lookRemote:FireServer(camera.CFrame.LookVector)
	end

	blink.Visible = mine == "free" and player:GetAttribute("Blinking") == true
	top.Text = Messages.status(state:GetAttribute("Phase"), state:GetAttribute("Cells"), Config.CellsNeeded, state:GetAttribute("Result"))
	hint.Text = Messages.hint(mine, player:GetAttribute("CanStruggle"), state:GetAttribute("Cells"), Config.CellsNeeded)
end)

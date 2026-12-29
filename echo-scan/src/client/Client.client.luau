local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")

local Config = require(ReplicatedStorage.Shared.Config)
local Messages = require(ReplicatedStorage.Shared.Messages)
local Layout = require(ReplicatedStorage.Shared.Layout)

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local state = ReplicatedStorage:WaitForChild("State")
local lookRemote = ReplicatedStorage:WaitForChild("Look")
local struggleRemote = ReplicatedStorage:WaitForChild("Struggle")
local foundRemote = ReplicatedStorage:WaitForChild("Found")
local voteRemote = ReplicatedStorage:WaitForChild("Vote")
local runRemote = ReplicatedStorage:WaitForChild("Run")
local reported = {}

local COLORS = {
	wall = Color3.fromRGB(0, 200, 255),
	floor = Color3.fromRGB(40, 80, 160),
	ceiling = Color3.fromRGB(70, 50, 130),
	stiller = Color3.fromRGB(255, 40, 60),
	statue = Color3.fromRGB(220, 220, 235),
	wall1 = Color3.fromRGB(0, 200, 255),
	wall2 = Color3.fromRGB(80, 200, 120),
	wall3 = Color3.fromRGB(70, 110, 255),
	wall4 = Color3.fromRGB(190, 130, 255),
	hedge = Color3.fromRGB(40, 150, 60),
	crate = Color3.fromRGB(200, 130, 70),
	sludge = Color3.fromRGB(150, 190, 0),
	board = Color3.fromRGB(255, 190, 120),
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
	local moving = kind == "stiller" or kind == "statue" or kind == "friend"
	local dot
	if moving then
		dot = newDot()
		table.insert(ghosts, { dot = dot, expires = os.clock() + (if kind == "statue" then 4 else 1.2) })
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

-- The scanner you hold: our own design, built from glowing blocks.
local gun = Instance.new("Model")
gun.Name = "LidarGun"
local gunParts = {}
local function gunPart(size, offset, color, shape)
	local p = newDot()
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.Color = color
	p.Parent = gun
	table.insert(gunParts, { part = p, offset = offset })
	return p
end
local SHELL, TRIM, GLOW = Color3.fromRGB(45, 52, 70), Color3.fromRGB(0, 170, 220), Color3.fromRGB(150, 245, 255)
gunPart(Vector3.new(0.34, 0.38, 1.3), CFrame.new(0, 0, 0), SHELL)
gunPart(Vector3.new(0.24, 0.6, 0.3), CFrame.new(0, -0.42, 0.35) * CFrame.Angles(math.rad(15), 0, 0), SHELL)
gunPart(Vector3.new(0.36, 0.06, 1.0), CFrame.new(0, 0.2, 0), TRIM)
gunPart(Vector3.new(0.2, 0.2, 0.5), CFrame.new(0, 0.3, 0.2), SHELL)
gunPart(Vector3.new(0.12, 0.12, 0.04), CFrame.new(0, 0.3, 0.47), GLOW)
gunPart(Vector3.new(0.3, 0.44, 0.44), CFrame.new(0, 0, -0.78) * CFrame.Angles(0, math.rad(90), 0), TRIM, Enum.PartType.Cylinder)
local lens = gunPart(Vector3.new(0.08, 0.26, 0.26), CFrame.new(0, 0, -0.95) * CFrame.Angles(0, math.rad(90), 0), GLOW, Enum.PartType.Cylinder)

local beams = {}
for i = 1, 4 do
	beams[i] = newDot()
	beams[i].Parent = gun
	beams[i].Transparency = 1
end
local beamCount = 0

local function beam(target)
	if beamCount >= #beams or not gun.Parent then return end
	beamCount += 1
	local b, from = beams[beamCount], lens.Position
	local length = (target - from).Magnitude
	b.Size = Vector3.new(0.02, 0.02, length)
	b.CFrame = CFrame.lookAt(from, target) * CFrame.new(0, 0, -length / 2)
	b.Color = GLOW
	b.Transparency = 0.5
end

local function holdGun(show, active)
	gun.Parent = if show then camera else nil
	beamCount = 0
	for _, b in beams do b.Transparency = 1 end
	if not show then return end
	local shake = if active then Vector3.new(math.random() - 0.5, math.random() - 0.5, 0) * 0.02 else Vector3.zero
	local base = camera.CFrame * CFrame.new(Vector3.new(0.85, -0.75, -1.9) + shake)
	for _, entry in gunParts do
		entry.part.CFrame = base * entry.offset
	end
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
	beam(hit.Position)
	-- Finding a statue may wake it.
	if kind == "statue" and model and os.clock() > (reported[model] or 0) then
		reported[model] = os.clock() + 1
		foundRemote:FireServer(model)
	end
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
	if state:GetAttribute("Phase") == "playing" then
		clearDots()
		reported = {}
	end
end)

-- Suspense: a heartbeat and red edge that grow as an awake Stiller gets close.
local danger = Instance.new("Frame")
danger.Size = UDim2.fromScale(1, 1)
danger.BackgroundTransparency = 1
danger.BorderSizePixel = 0
danger.Parent = gui
local edge = Instance.new("UIStroke")
edge.Color = Color3.fromRGB(200, 0, 20)
edge.Thickness = 30
edge.Transparency = 1
edge.Parent = danger

local zoneLabel = text(0.13, 18)
zoneLabel.TextTransparency = 0.4
local alert = text(0.35, 48)
alert.TextColor3 = Color3.fromRGB(255, 70, 70)
local alertUntil = 0

local thump = Instance.new("Sound")
thump.SoundId = "rbxasset://sounds/electronicpingshort.wav"
thump.PlaybackSpeed = 0.25
thump.Parent = gui
local nextThump = 0

local function shout(message, seconds)
	alert.Text = message
	alertUntil = os.clock() + seconds
end
player:GetAttributeChangedSignal("Creak"):Connect(function() shout("CREAK! Something heard you.", 2) end)
player:GetAttributeChangedSignal("Status"):Connect(function()
	if player:GetAttribute("Status") == "grabbed" then shout("GOT YOU!", 2.5) end
end)

local function closestAwake(position)
	local best = math.huge
	local folder = workspace:FindFirstChild("Creatures")
	for _, model in (if folder then folder:GetChildren() else {}) do
		local torso = model.PrimaryPart
		if torso and torso:GetAttribute("ScanKind") == "stiller" then
			best = math.min(best, (torso.Position - position).Magnitude)
		end
	end
	return best
end

local function suspense(mine)
	local character = player.Character
	local body = character and character:FindFirstChild("HumanoidRootPart")
	local near = 0
	if body and mine ~= "lobby" then
		near = math.clamp(1 - (closestAwake(body.Position) - 6) / 34, 0, 1)
		local n = Config.GridSize
		local x = math.clamp(math.floor(body.Position.X / Config.CellSize) + 1, 1, n)
		local y = math.clamp(math.floor(body.Position.Z / Config.CellSize) + 1, 1, n)
		zoneLabel.Text = Layout.Zones[Layout.zone(n, x, y)]
	else
		zoneLabel.Text = ""
	end
	edge.Transparency = 1 - near * 0.7
	if near > 0 and os.clock() > nextThump then
		nextThump = os.clock() + 1.1 - near * 0.75
		thump.Volume = near
		thump:Play()
	end
	alert.Visible = os.clock() < alertUntil
end

-- Lobby: pick which version to play.
local picker = Instance.new("Frame")
picker.AnchorPoint = Vector2.new(0.5, 0.5)
picker.Position = UDim2.fromScale(0.5, 0.5)
picker.Size = UDim2.new(0.8, 0, 0, 220)
picker.BackgroundTransparency = 1
picker.Parent = gui
local sizeLimit = Instance.new("UISizeConstraint")
sizeLimit.MaxSize = Vector2.new(420, 220)
sizeLimit.Parent = picker
local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 8)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = picker

local buttons = {}
for order, name in Config.ModeOrder do
	local button = Instance.new("TextButton")
	button.LayoutOrder = order
	button.Size = UDim2.new(1, 0, 0, 64)
	button.BackgroundColor3 = Color3.fromRGB(30, 35, 55)
	button.TextColor3 = Color3.new(1, 1, 1)
	button.Font = Enum.Font.GothamMedium
	button.TextSize = 17
	button.TextWrapped = true
	button.Text = name .. "\n" .. Config.Modes[name].about
	button.Parent = picker
	button.Activated:Connect(function() voteRemote:FireServer(name) end)
	buttons[name] = button
end

local function showPicker(mine)
	picker.Visible = mine == "lobby"
	for name, button in buttons do
		button.BackgroundColor3 = if player:GetAttribute("Vote") == name
			then Color3.fromRGB(0, 120, 170)
			else Color3.fromRGB(30, 35, 55)
	end
end

-- Running, the run meter, footsteps and breathing.
ContextActionService:BindAction("Run", function(_, inputState)
	runRemote:FireServer(inputState == Enum.UserInputState.Begin)
	return Enum.ContextActionResult.Pass
end, true, Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL3)
ContextActionService:SetTitle("Run", "Run")

local meter = Instance.new("Frame")
meter.AnchorPoint = Vector2.new(0.5, 0)
meter.Position = UDim2.fromScale(0.5, 0.9)
meter.Size = UDim2.fromOffset(240, 14)
meter.BackgroundColor3 = Color3.fromRGB(35, 40, 55)
meter.BorderSizePixel = 0
meter.Parent = gui
local fill = Instance.new("Frame")
fill.BorderSizePixel = 0
fill.Parent = meter
local meterLabel = text(0.925, 14)

local function makeSound(name, volume)
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = Config.Sounds[name].id
	sound.PlaybackSpeed = Config.Sounds[name].speed
	sound.Volume = volume
	sound.Parent = gui
	return sound
end
local footstep = makeSound("Footstep", 0.6)
local breathing = makeSound("Breath", 0)
local nextStep, nextBreath, breathEnds = 0, 0, 0

local function body(mine, now)
	local playing = mine == "free"
	local energy = player:GetAttribute("Stamina") or 1
	local running = playing and player:GetAttribute("Running") == true
	meter.Visible = playing
	meterLabel.Visible = playing
	fill.Size = UDim2.fromScale(energy, 1)
	fill.BackgroundColor3 = if energy > 0.3 then Color3.fromRGB(90, 220, 255) else Color3.fromRGB(255, 110, 70)
	meterLabel.Text = if energy < 0.3 and not running then "Catch your breath" else "Run: hold Shift"

	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not rootPart then return end

	-- We play our own footsteps, so silence the standard ones for you.
	local standard = rootPart:FindFirstChild("Running")
	if standard then standard.Volume = 0 end

	local velocity = rootPart.AssemblyLinearVelocity
	local moving = Vector3.new(velocity.X, 0, velocity.Z).Magnitude > 2
	if mine ~= "grabbed" and moving and humanoid.FloorMaterial ~= Enum.Material.Air and now > nextStep then
		nextStep = now + (if running then 0.27 else 0.42)
		footstep.TimePosition = 0
		footstep.Volume = if running then 1 else 0.6
		footstep:Play()
	end

	-- Breathing while running, and afterwards until you have recovered.
	if playing and (running or energy < 0.6) then
		local effort = 1 - energy
		breathing.Volume = 0.35 + effort * 0.65
		if now > nextBreath then
			nextBreath = now + 1.3 - effort * 0.5
			breathEnds = now + 0.7
			breathing.TimePosition = 0
			breathing:Play()
		end
	end
	if now > breathEnds then breathing:Stop() end
end

local landSound = Instance.new("Sound")
landSound.SoundId = "rbxasset://sounds/action_jump_land.mp3"
landSound.Volume = 1
landSound.Parent = player:WaitForChild("PlayerGui")

local cameraOffsetY = 0

local function setupCharacter(character)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end

	humanoid.StateChanged:Connect(function(_, newState)
		if newState == Enum.HumanoidStateType.Landed then
			-- Camera dip effect
			cameraOffsetY = -0.5
			-- Play landing sound
			landSound.TimePosition = 0
			landSound:Play()
		end
	end)
end

-- Set up initial character
if player.Character then
	setupCharacter(player.Character)
end

-- Set up character when respawned
player.CharacterAdded:Connect(setupCharacter)

local sendTimer = 0
RunService.RenderStepped:Connect(function(dt)
	local mine = player:GetAttribute("Status")
	player.CameraMode = if mine == "lobby" then Enum.CameraMode.Classic else Enum.CameraMode.LockFirstPerson

	holdGun(mine ~= "lobby", scanning and mine == "free")
	if scanning and mine ~= "lobby" then
		for _ = 1, Config.Modes[state:GetAttribute("Mode")].Rays do ray(math.rad(14)) end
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

	-- Apply camera offset dip
	if cameraOffsetY ~= 0 then
		local dip = math.clamp(math.abs(cameraOffsetY) - dt * 2, 0, 0.5)
		if dip > 0.01 then
			camera.CFrame = camera.CFrame * CFrame.new(0, -dip, 0)
			cameraOffsetY = -dip
		else
			cameraOffsetY = 0
		end
	end

	suspense(mine)
	body(mine, os.clock())
	showPicker(mine)
	if mine == "lobby" then
		zoneLabel.Text = "Pick a version. Next game: " .. state:GetAttribute("NextMode")
	end
	blink.Visible = mine == "free" and player:GetAttribute("Blinking") == true
	top.Text = Messages.status(state:GetAttribute("Phase"), state:GetAttribute("Cells"), Config.CellsNeeded, state:GetAttribute("Result"))
	hint.Text = Messages.hint(mine, player:GetAttribute("CanStruggle"), state:GetAttribute("Cells"), Config.CellsNeeded)
end)

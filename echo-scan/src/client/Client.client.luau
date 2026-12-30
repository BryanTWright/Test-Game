local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.Config)
local Messages = require(ReplicatedStorage.Shared.Messages)
local Layout = require(ReplicatedStorage.Shared.Layout)
local Palette = require(ReplicatedStorage.Shared.Palette)
local Roles = require(ReplicatedStorage.Shared.Roles)
local DotGrid = require(ReplicatedStorage.Shared.DotGrid)
local SculptRay = require(ReplicatedStorage.Shared.SculptRay)
local Reveal = require(ReplicatedStorage.Shared.Reveal)

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local reveal = Reveal.new(camera)
local state = ReplicatedStorage:WaitForChild("State")
local lookRemote = ReplicatedStorage:WaitForChild("Look")
local struggleRemote = ReplicatedStorage:WaitForChild("Struggle")
local foundRemote = ReplicatedStorage:WaitForChild("Found")
local voteRemote = ReplicatedStorage:WaitForChild("Vote")
local crewRemote = ReplicatedStorage:WaitForChild("Crew")
local runRemote = ReplicatedStorage:WaitForChild("Run")
local dotsRemote = ReplicatedStorage:WaitForChild("Dots")
local hideRemote = ReplicatedStorage:WaitForChild("Hide")
local scanRemote = ReplicatedStorage:WaitForChild("Scanning")
local outgoing, sendDots = {}, 0 -- dots waiting to be shared with the team
local battery = 1
local reported = {}
local toured = {} -- areas whose tip you have seen this round
local hidePrompts = {} -- hiding places you have scanned, and their prompts
local justFoundHiding = false

local COLORS = Palette.Colors

local dotFolder = Instance.new("Folder")
dotFolder.Name = "Dots"
dotFolder.Parent = workspace

-- One of my crew role's numbers, or the normal value.
local function roleValue(number, normal)
	return Roles.value(player:GetAttribute("CrewRole"), number, normal)
end

local function newDot()
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Material = Enum.Material.Neon
	p.Size = Vector3.new(0.14, 0.14, 0.14)
	p.Parent = dotFolder
	return p
end

local phone = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local function newGrid()
	return DotGrid.new(if phone then Config.PhoneDotSpacing else Config.DotSpacing, if phone then Config.PhoneDots else Config.MaxDots,
		if phone then Config.PhoneTraceDots else Config.TraceDots)
end
local dots, grid = {}, newGrid()
local ghosts = {} -- dots on moving things fade after a while
local ghostAt = {} -- the fading dot already on each spot, so staring does not pile them up

local function roomAt(position)
	local n = Config.GridSize
	local x = math.clamp(math.floor(position.X / Config.CellSize) + 1, 1, n)
	local y = math.clamp(math.floor(position.Z / Config.CellSize) + 1, 1, n)
	return (y - 1) * n + x
end

-- Rooms with at least one dot, for "Mapped 12%".
local mapped = { rooms = {}, count = 0 }

-- tone is set for points on a sculpted monster, which get much finer dots.
local function place(position, kind, tone)
	local moving = kind == "stiller" or kind == "statue" or kind == "friend"
	local dot
	if moving then
		local fine = if tone then 10 else 3
		local key = `{kind}:{math.floor(position.X * fine)}:{math.floor(position.Y * fine)}:{math.floor(position.Z * fine)}`
		local expires = os.clock() + (if kind == "friend" then 1.2 else Config.MonsterDotSeconds)
		if ghostAt[key] then
			ghostAt[key].expires = expires
			return
		end
		dot = newDot()
		ghostAt[key] = { dot = dot, expires = expires, key = key }
		table.insert(ghosts, ghostAt[key])
		if #ghosts > 9000 then
			local oldest = table.remove(ghosts, 1)
			ghostAt[oldest.key] = nil
			oldest.dot:Destroy()
		end
	else
		-- Floors and ceilings are painted more thinly, so walls stay much longer. Wall art is finer.
		local fine = if kind == "floor" or kind == "ceiling" then 0.5 elseif kind == "art" then 2 else 1
		local slot, keep = DotGrid.claim(grid, position.X * fine, position.Y * fine, position.Z * fine, kind or "wall")
		if not slot then return end -- already painted
		if keep then dots[slot] = nil end
		local room = roomAt(position)
		if not mapped.rooms[room] then
			mapped.rooms[room] = true
			mapped.count += 1
		end
		dot = dots[slot]
		if not dot then
			dot = newDot()
			dots[slot] = dot
		end
	end
	local colour = COLORS[kind] or COLORS.wall
	local skin = Palette.Skins[player:GetAttribute("DotSkin") or ""]
	if skin and not moving and not Palette.Fixed[kind or "wall"] then colour = colour:Lerp(skin, 0.7) end
	dot.Color = Palette.shade(colour, kind or "wall", position)
	-- Depth: what is close is drawn brighter and finer, what is far is dim and grainy.
	local away = (position - camera.CFrame.Position).Magnitude
	if not moving then
		dot.Color = Color3.new():Lerp(dot.Color, math.clamp(1.15 - away / 90, 0.4, 1))
		local size = math.clamp(0.1 + away * 0.002, 0.1, 0.2)
		if kind == "art" or Palette.Fixed[kind] then size += 0.03 end -- things worth finding
		dot.Size = Vector3.new(size, size, size)
	end
	if tone then
		local c = dot.Color
		dot.Color = if tone == "eye" then Color3.fromRGB(255, 244, 180)
			else Color3.new(math.min(c.R * tone, 1), math.min(c.G * tone, 1), math.min(c.B * tone, 1))
		dot.Size = if tone == "eye" then Vector3.new(0.13, 0.13, 0.13) else Vector3.new(0.11, 0.11, 0.11)
	end
	dot.Position = position
end

local function clearDots()
	dotFolder:ClearAllChildren()
	dots, grid, ghosts, ghostAt = {}, newGrid(), {}, {}
	mapped = { rooms = {}, count = 0 }
end

-- A vault door that opens or a floor that breaks takes its dots with it.
workspace.DescendantRemoving:Connect(function(part)
	local kind = part:GetAttribute("ScanKind")
	if kind ~= "vault" and kind ~= "crack" then return end
	for _, slot in DotGrid.forget(grid, kind) do
		if dots[slot] then
			dots[slot]:Destroy()
			dots[slot] = nil
		end
	end
end)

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

-- Scanning a hiding place lets you use it. Only you see the prompt.
local function foundHiding(model)
	if player:GetAttribute("Status") ~= "free" or not model.PrimaryPart then return end
	hideRemote:FireServer("found", model)
	if hidePrompts[model] then return end
	justFoundHiding = next(hidePrompts) == nil
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Hide"
	prompt.HoldDuration = Config.Hiding.HoldSeconds
	prompt.MaxActivationDistance = Config.Hiding.Range
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false
	prompt.Parent = model.PrimaryPart
	prompt.Triggered:Connect(function() hideRemote:FireServer("enter", model) end)
	hidePrompts[model] = prompt
end

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude

-- Sculpted monsters are only invisible boxes in the world. Their true shape is worked out here.
local shroud = {
	statue = SculptRay.build(require(ReplicatedStorage.Shared.ShroudRest)),
	stiller = SculptRay.build(require(ReplicatedStorage.Shared.ShroudAwake)),
}
-- Brightness of stone, mask, cloth, fangs and eyes. The last shade, a hole, paints nothing.
local TONES = { 0.8, 1.2, 0.45, 1.5, "eye" }

-- Returns where the scan lands, what is there, and the shade on a sculpted monster.
local function look(direction)
	local from = camera.CFrame.Position
	local range = Config.ScanRange * roleValue("ScanRange", 1)
	local skip = { player.Character, dotFolder }
	for _ = 1, 4 do
		params.FilterDescendantsInstances = skip
		local hit = workspace:Raycast(from, direction * range, params)
		if not hit then return nil end
		local model = hit.Instance:FindFirstAncestorOfClass("Model")
		local kind = hit.Instance:GetAttribute("ScanKind")
		if not model or model:GetAttribute("Sculpt") == nil then return hit.Position, kind, hit.Instance, model end
		local torso = model.PrimaryPart
		if torso then
			local o = torso.CFrame:PointToObjectSpace(from)
			local d = torso.CFrame:VectorToObjectSpace(direction)
			local distance, shade, light = SculptRay.cast(shroud[kind] or shroud.statue, o.X, o.Y, o.Z, d.X, d.Y, d.Z)
			if distance and distance <= range then
				return from + direction * distance, kind, hit.Instance, model, shade, light
			end
		end
		table.insert(skip, model) -- the ray slipped past it
	end
	return nil
end

local function ray(spread)
	local direction = (camera.CFrame
		* CFrame.Angles(0, 0, math.random() * math.pi * 2)
		* CFrame.Angles(math.sqrt(math.random()) * spread, 0, 0)).LookVector
	local position, kind, _, model, shade, light = look(direction)
	if not position then return end
	if model and Players:GetPlayerFromCharacter(model) then kind = "friend" end
	if not shade then
		place(position, kind)
	elseif TONES[shade] then
		local tone = TONES[shade]
		place(position, kind, if tone == "eye" then tone else tone * light)
	end
	beam(position)
	-- Share a sample of what stays put. Moving things are never shared.
	local shared = kind or "wall"
	if shared ~= "friend" and shared ~= "stiller" and shared ~= "statue" and #outgoing < 40 and math.random() < 0.35 then
		table.insert(outgoing, { position, shared })
	end
	if kind == "hide" and model and os.clock() > (reported[model] or 0) then
		reported[model] = os.clock() + 1
		foundHiding(model)
	end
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
	local uses = Config.Modes[state:GetAttribute("Mode")].Battery
	if inputState == Enum.UserInputState.Begin and player:GetAttribute("Status") ~= "hidden" and os.clock() > sweepReady and (not uses or battery >= Config.SweepCost) then
		sweepReady = os.clock() + 4
		if uses then battery -= Config.SweepCost end
		scanRemote:FireServer("sweep")
		for _ = 1, 450 do ray(math.rad(55)) end
		reveal.flash()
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
		toured = {}
		reported, hidePrompts, justFoundHiding = {}, {}, false
	end
end)

-- Suspense: a heartbeat and red edge that grow as an awake Stiller gets close.
local danger = Instance.new("Frame")
danger.Size = UDim2.fromScale(1, 1)
danger.BackgroundTransparency = 1
danger.BorderSizePixel = 0
danger.Parent = gui
local edge = Instance.new("UIStroke")
edge.Color = Color3.fromRGB(190, 175, 140)
edge.Thickness = 30
edge.Transparency = 1
edge.Parent = danger

local zoneLabel = text(0.13, 18)
zoneLabel.TextTransparency = 0.4
local alert = text(0.35, 48)
alert.TextColor3 = Color3.fromRGB(235, 225, 195)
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
player:GetAttributeChangedSignal("TooLoud"):Connect(function()
	shout(if player:GetAttribute("TooLoud") > 0 then "TOO LOUD! Something heard you." else "Too loud! You got lucky.", 2)
end)
player:GetAttributeChangedSignal("Cracking"):Connect(function() shout("The floor is cracking! Move!", 1.5) end)
player:GetAttributeChangedSignal("Creak"):Connect(function() shout("CREAK! Something heard you.", 2) end)
local shakeUntil = 0 -- the camera trembles for a moment when you are caught
player:GetAttributeChangedSignal("Status"):Connect(function()
	if player:GetAttribute("Status") == "grabbed" then
		shout("GOT YOU!", 2.5)
		shakeUntil = os.clock() + 1
	end
end)

-- Hiding: E (or the Leave button) gets you out early.
player:GetAttributeChangedSignal("Status"):Connect(function()
	if player:GetAttribute("Status") == "hidden" then
		ContextActionService:BindAction("Leave", function(_, inputState)
			if inputState == Enum.UserInputState.Begin then hideRemote:FireServer("leave") end
		end, true, Enum.KeyCode.E, Enum.KeyCode.ButtonB)
		ContextActionService:SetTitle("Leave", "Leave")
	else
		ContextActionService:UnbindAction("Leave")
	end
end)

local function hiding(mine)
	if justFoundHiding then
		justFoundHiding = false
		shout("Hiding place found!", 2)
	end
	local character = player.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	local here = rootPart and roomAt(rootPart.Position)
	for model, prompt in hidePrompts do
		prompt.Enabled = mine == "free" and model:GetAttribute("Open") == true and model:GetAttribute("Room") == here
	end
end

-- A Medic sees the quick rescue prompt. Everyone else sees the normal one.
local function rescuePrompts()
	local medic = player:GetAttribute("CrewRole") == "medic"
	for _, other in Players:GetPlayers() do
		local rootPart = other.Character and other.Character:FindFirstChild("HumanoidRootPart")
		local normal = rootPart and rootPart:FindFirstChild("Rescue")
		local quick = rootPart and rootPart:FindFirstChild("QuickRescue")
		if normal and quick then
			normal.Enabled = not medic
			quick.Enabled = medic
		end
	end
end

player:GetAttributeChangedSignal("Role"):Connect(function()
	local role = Roles.find(player:GetAttribute("Role"))
	shout(if role then `{role.name} chosen` else "No role", 2)
end)

-- Made here, above the code that turns it up and down.
local music = Instance.new("Sound")
music.Name, music.Looped, music.Volume = "Music", true, 0.2
music.SoundId, music.PlaybackSpeed = Config.Sounds.Music.id, Config.Sounds.Music.speed
music.Parent = game:GetService("SoundService") -- so it survives respawning
music:Play()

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
		-- Once per area each round, and never over the top of a warning.
		local area = zoneLabel.Text
		if mine == "free" and state:GetAttribute("Phase") == "playing" and not toured[area] and os.clock() > alertUntil then
			toured[area] = true
			shout(Messages.ZoneTips[area], 4)
		end
		local role = Roles.find(player:GetAttribute("CrewRole"))
		if role then zoneLabel.Text ..= " | " .. role.name end
		local signal = player:GetAttribute("Signal") or ""
		if signal ~= "" then zoneLabel.Text ..= " | Radio signal: " .. signal end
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
	-- The music swells and quickens as an awake monster closes in.
	music.Volume = if mine == "lobby" then 0.2 else 0.45 + 0.45 * near
	music.PlaybackSpeed = Config.Sounds.Music.speed * (1 + 0.12 * near)
end

-- Lobby: pick which version to play.
local picker = Instance.new("Frame")
picker.AnchorPoint = Vector2.new(0, 0.5)
picker.Position = UDim2.new(0, 12, 0.5, 0)
picker.Size = UDim2.new(0.3, 0, 0, 320)
picker.BackgroundTransparency = 1
picker.Parent = gui
local sizeLimit = Instance.new("UISizeConstraint")
sizeLimit.MaxSize = Vector2.new(280, 320)
sizeLimit.MinSize = Vector2.new(230, 320)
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

-- The captain (first aboard) picks how many are coming.
local crewRow = Instance.new("Frame")
crewRow.LayoutOrder = 10
crewRow.Size = UDim2.new(1, 0, 0, 40)
crewRow.BackgroundTransparency = 1
crewRow.Parent = picker
local rowLayout = Instance.new("UIListLayout")
rowLayout.FillDirection = Enum.FillDirection.Horizontal
rowLayout.Padding = UDim.new(0, 6)
rowLayout.Parent = crewRow

local crewButtons = {}
for size = 1, Config.MaxCrew do
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1 / Config.MaxCrew, -5, 1, 0)
	button.TextColor3 = Color3.new(1, 1, 1)
	button.Font = Enum.Font.GothamMedium
	button.TextSize = 16
	button.Text = tostring(size)
	button.Parent = crewRow
	button.Activated:Connect(function() crewRemote:FireServer(size) end)
	crewButtons[size] = button
end

local readyButton = Instance.new("TextButton")
readyButton.LayoutOrder = 11
readyButton.Size = UDim2.new(1, 0, 0, 48)
readyButton.BackgroundColor3 = Color3.fromRGB(150, 118, 70)
readyButton.TextColor3 = Color3.new(1, 1, 1)
readyButton.Font = Enum.Font.GothamBold
readyButton.TextSize = 18
readyButton.Parent = picker
readyButton.Activated:Connect(function() crewRemote:FireServer("ready") end)

-- The radio (a lost explorer asking for help) and news for the whole crew.
local radioLabel = text(0.24, 18)
radioLabel.TextColor3 = Color3.fromRGB(236, 200, 130)
local radioUntil = 0
local radioBeep = Instance.new("Sound")
radioBeep.SoundId = "rbxasset://sounds/electronicpingshort.wav"
radioBeep.Volume = 0.4
radioBeep.Parent = gui
local function announce(attribute, before)
	state:GetAttributeChangedSignal(attribute):Connect(function()
		local line = state:GetAttribute(attribute)
		if line == "" or player:GetAttribute("Status") == "lobby" then return end
		radioLabel.Text = before .. line
		radioUntil = os.clock() + Config.Distress.ShowSeconds
		if attribute == "Radio" then radioBeep:Play() end
	end)
end
announce("Radio", "Radio | ")
announce("Notice", "")

-- The final chase starts with a short, gentle rumble.
local rumble = Instance.new("Sound")
rumble.SoundId = Config.Sounds.StoneDrag.id
rumble.PlaybackSpeed = 0.2
rumble.Volume = 1.5
rumble.Looped = true
rumble.Parent = gui
local rumbleUntil, escaping = 0, false
local function showEscape(mine)
	local left = state:GetAttribute("Escape")
	local now = left ~= 0 and mine ~= "lobby"
	if now and not escaping then rumbleUntil = os.clock() + 2.5 end
	escaping = now
	local shaking = now and os.clock() < rumbleUntil
	if rumble.Playing ~= shaking then rumble.Playing = shaking end
	if shaking then
		camera.CFrame *= CFrame.new((math.random() - 0.5) * 0.08, (math.random() - 0.5) * 0.08, 0)
	end
	if not now or state:GetAttribute("Phase") ~= "playing" then return end
	if Config.Modes[state:GetAttribute("Mode")].Chase > 0 then
		top.Text = `Run for the ship! {math.max(left, 0)}s`
	else
		top.Text = if left > 0 then `Lift off in {left}s. No rush!` else "The Lantern Moth is ready when you are."
	end
end
local function showRadio(mine)
	radioLabel.Visible = mine ~= "lobby" and os.clock() < radioUntil
end

-- Everyone in the lobby sees who is aboard and their roles, captain first.
local rosterLabel = text(0.17, 16)
rosterLabel.TextColor3 = Color3.fromRGB(236, 200, 130)
local function showRoster(mine)
	local names = {}
	for _, other in Players:GetPlayers() do
		if other:GetAttribute("Aboard") ~= true then continue end
		local isCaptain = other.Name == state:GetAttribute("Captain")
		local role = Roles.find(other:GetAttribute("CrewRole"))
		local notes = {}
		if isCaptain then table.insert(notes, "captain") end
		if role then table.insert(notes, role.name) end
		local entry = other.DisplayName .. (if #notes > 0 then ` ({table.concat(notes, ", ")})` else "")
		table.insert(names, if isCaptain then 1 else #names + 1, entry)
	end
	rosterLabel.Visible = mine == "lobby" and #names > 0
	rosterLabel.Text = "Aboard: " .. table.concat(names, ", ")
end

local function showPicker(mine)
	local isCaptain = state:GetAttribute("Captain") == player.Name
	crewRow.Visible = isCaptain
	readyButton.Visible = isCaptain and state:GetAttribute("Launch") == 0
	readyButton.Text = `READY TO LAUNCH ({state:GetAttribute("Waiting")}s)`
	for size, button in crewButtons do
		button.BackgroundColor3 = if state:GetAttribute("CrewSize") == size
			then Color3.fromRGB(150, 118, 70)
			else Color3.fromRGB(30, 35, 55)
		button.TextTransparency = if state:GetAttribute("Captain") == player.Name then 0 else 0.5
	end
	picker.Visible = mine == "lobby" and player:GetAttribute("Aboard") == true
	local votes = {}
	for _, other in Players:GetPlayers() do
		local vote = other:GetAttribute("Vote")
		if vote then votes[vote] = (votes[vote] or 0) + 1 end
	end
	for name, button in buttons do
		local count = votes[name] or 0
		local tally = if count == 0 then "" elseif count == 1 then " (1 vote)" else ` ({count} votes)`
		button.Text = `{name}{tally}\n{Config.Modes[name].about}`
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

local cellBar = Instance.new("Frame")
cellBar.AnchorPoint = Vector2.new(0.5, 0)
cellBar.Position = UDim2.fromScale(0.5, 0.87)
cellBar.Size = UDim2.fromOffset(240, 8)
cellBar.BackgroundColor3 = Color3.fromRGB(35, 40, 55)
cellBar.BorderSizePixel = 0
cellBar.Parent = gui
local cellFill = Instance.new("Frame")
cellFill.BorderSizePixel = 0
cellFill.BackgroundColor3 = Color3.fromRGB(238, 212, 150)
cellFill.Parent = cellBar

dotsRemote.OnClientEvent:Connect(function(batch)
	for _, dot in batch do place(dot[1], dot[2]) end
end)

local function scanner(mine, dt)
	local uses = Config.Modes[state:GetAttribute("Mode")].Battery
	if mine == "lobby" then
		battery = 1
		table.clear(outgoing)
	elseif uses and scanning and mine ~= "hidden" and battery > 0 then
		local longer = if player:GetAttribute("Own_battery") then 1.5 else 1
		battery = math.max(0, battery - dt / (Config.ScanSeconds * longer))
	elseif not scanning then
		battery = math.min(1, battery + dt * roleValue("Recharge", 1) / Config.RechargeSeconds)
	end
	cellBar.Visible = uses and mine ~= "lobby"
	cellFill.Size = UDim2.fromScale(battery, 1)

	sendDots += dt
	if sendDots > 0.25 and #outgoing > 0 then
		sendDots = 0
		dotsRemote:FireServer(outgoing)
		outgoing = {}
	end
end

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

local tick = Instance.new("Sound")
tick.Name, tick.SoundId = "ScanTick", Config.Sounds.ScanTick.id
tick.PlaybackSpeed, tick.Volume = Config.Sounds.ScanTick.speed, 0.15
tick.Parent = game:GetService("SoundService")
local nextTick = 0

local function setupCharacter(character)
	local humanoid = character:WaitForChild("Humanoid", 10)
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

-- The old-film tint and a gentle projector flicker.
local film = Instance.new("ColorCorrectionEffect")
film.Saturation = Palette.Film.Saturation
film.Contrast = Palette.Film.Contrast
film.TintColor = Palette.Film.Tint
film.Parent = game:GetService("Lighting")
local glow = Instance.new("BloomEffect")
glow.Intensity, glow.Size, glow.Threshold = 0.7, 18, 0.8
glow.Parent = game:GetService("Lighting")

-- Store items that change the scanner.
player:GetAttributeChangedSignal("Refill"):Connect(function() battery = 1 end)
player:GetAttributeChangedSignal("Warded"):Connect(function() shout("Your Stone Ward broke the grab!", 2.5) end)
player:GetAttributeChangedSignal("Own_founder"):Connect(function()
	for _, entry in gunParts do
		if entry.part.Color == TRIM then entry.part.Color = Color3.fromRGB(214, 176, 90) end
	end
end)

-- How much noise your scanner is making. Full means something hears you.
local noiseBar = Instance.new("Frame")
noiseBar.AnchorPoint = Vector2.new(0.5, 0)
noiseBar.Position = UDim2.fromScale(0.5, 0.795)
noiseBar.Size = UDim2.fromOffset(240, 8)
noiseBar.BackgroundColor3 = Color3.fromRGB(35, 40, 55)
noiseBar.BorderSizePixel = 0
noiseBar.Visible = false
noiseBar.Parent = gui
local noiseFill = Instance.new("Frame")
noiseFill.BorderSizePixel = 0
noiseFill.Parent = noiseBar
local noiseLabel = text(0.755, 14)
local toldScanning = false
local function showNoise(mine, active)
	if active ~= toldScanning then
		toldScanning = active
		scanRemote:FireServer(active)
	end
	local shown = mine == "free" and Config.Modes[state:GetAttribute("Mode")].Noise > 0
	noiseBar.Visible, noiseLabel.Visible = shown, shown
	if not shown then return end
	local level = player:GetAttribute("Noise") or 0
	noiseFill.Size = UDim2.fromScale(math.min(level, 1), 1)
	noiseFill.BackgroundColor3 = Color3.fromRGB(150, 170, 160):Lerp(Color3.fromRGB(255, 96, 60), math.min(level, 1))
	noiseLabel.Text = if level > 0.7 then "Noise: stop scanning!" else "Noise"
end

-- A strip above the objective: one mark for each objective, then one for the gate or ship.
local progressLine = Instance.new("Frame")
progressLine.AnchorPoint = Vector2.new(0.5, 0)
progressLine.Position = UDim2.fromScale(0.5, 0.055)
progressLine.Size = UDim2.new(0.3, 0, 0, 6)
progressLine.BackgroundTransparency = 1
progressLine.Visible = false
progressLine.Parent = gui
local progressMarks = {}
local MARK_OFF, MARK_DONE, MARK_EXIT = Color3.fromRGB(45, 50, 62), Color3.fromRGB(236, 200, 130), Color3.fromRGB(178, 222, 188)
local function showProgress(mine)
	progressLine.Visible = state:GetAttribute("Phase") == "playing" and mine ~= "lobby" and (state:GetAttribute("Needed") or 0) > 0
	if not progressLine.Visible then return end
	local cells, needed = state:GetAttribute("Cells") or 0, state:GetAttribute("Needed") or 0
	local total = needed + 1
	if #progressMarks ~= total then
		for _, mark in progressMarks do mark:Destroy() end
		progressMarks = {}
		for i = 1, total do
			local mark = Instance.new("Frame")
			mark.Position = UDim2.new((i - 1) / total, 2, 0, 0)
			mark.Size = UDim2.new(1 / total, -4, 1, 0)
			mark.BorderSizePixel = 0
			mark.Parent = progressLine
			progressMarks[i] = mark
		end
	end
	for i, mark in progressMarks do
		mark.BackgroundColor3 = if i == total then (if cells >= needed then MARK_EXIT else MARK_OFF)
			elseif i <= cells then MARK_DONE else MARK_OFF
	end
end

local sendTimer = 0
RunService.RenderStepped:Connect(function(dt)
	local mine = player:GetAttribute("Status")
	player.CameraMode = if mine == "lobby" then Enum.CameraMode.Classic else Enum.CameraMode.LockFirstPerson

	holdGun(mine ~= "lobby" and mine ~= "hidden", scanning and mine == "free")
	scanner(mine, dt)
	local active = scanning and mine ~= "lobby" and mine ~= "hidden" and (battery > 0 or not Config.Modes[state:GetAttribute("Mode")].Battery)
	reveal.step(dt, active, mine ~= "lobby" and mine ~= "hidden")
	-- A soft tick while scanning, at most 8 a second.
	if active and os.clock() >= nextTick then
		nextTick = os.clock() + 0.125
		tick:Play()
	end
	-- Gentle, and it dies away over the second. No flashing.
	local shake = shakeUntil - os.clock()
	if shake > 0 then
		local t = os.clock() * 25
		camera.CFrame *= CFrame.new(math.noise(t, 0) * 0.3 * shake, math.noise(0, t) * 0.3 * shake, 0)
	end
	showNoise(mine, active)
	if active then
		for _ = 1, Config.Modes[state:GetAttribute("Mode")].Rays do ray(math.rad(14)) end
	end

	for i = #ghosts, 1, -1 do
		if os.clock() > ghosts[i].expires then
			ghostAt[ghosts[i].key] = nil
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

	film.Brightness = -math.abs(math.noise(os.clock() * 9)) * Palette.Film.Flicker
	suspense(mine)
	hiding(mine)
	rescuePrompts()
	showRadio(mine)
	body(mine, os.clock())
	showPicker(mine)
	showRoster(mine)
	showProgress(mine)
	if mine == "lobby" then
		local launch = state:GetAttribute("Launch")
		zoneLabel.Text = if launch > 0 then `Lift off in {launch}...`
			else `Stage {state:GetAttribute("Stage")}: {state:GetAttribute("StageName")} | {state:GetAttribute("NextMode")} | Aboard {state:GetAttribute("Aboard")}/{state:GetAttribute("CrewSize")}`
	end
	blink.Visible = mine == "free" and player:GetAttribute("Blinking") == true
	local cells, needed = state:GetAttribute("Cells"), state:GetAttribute("Needed")
	top.Text = Messages.status(state:GetAttribute("Phase"), cells, needed, state:GetAttribute("Result"))
	hint.Text = Messages.hint(mine, player:GetAttribute("CanStruggle"), cells, needed)
	if mine == "lobby" then
		if state:GetAttribute("Result") == "" then top.Text = "Find the lost team. Then get off this planet." end
		local captain, launch = state:GetAttribute("Captain"), state:GetAttribute("Launch")
		hint.Text = if captain == "" then "Shop at the stall, then board the Lantern Moth."
			elseif captain == player.Name then "You are captain. Pick seats, then press Ready."
			elseif launch > 0 then "Get aboard!"
			else `{captain} is captain. Board within {state:GetAttribute("Waiting")}s.`
		local wanted = Roles.find(player:GetAttribute("Role"))
		if wanted and player:GetAttribute("Aboard") and player:GetAttribute("CrewRole") == "" then
			hint.Text = `This crew has no room for another {wanted.name}. Swap at the camp, or go without a role.`
		end
	elseif state:GetAttribute("Phase") == "playing" then
		local count = if needed > 0 then ` ({cells}/{needed})` else ""
		top.Text = state:GetAttribute("Objective") .. count
		local goal = player:GetAttribute("GoalAt")
		local body = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if mine == "free" and goal and body then
			local to = (goal - body.Position) * Vector3.new(1, 0, 1)
			local look, side = camera.CFrame.LookVector * Vector3.new(1, 0, 1), camera.CFrame.RightVector
			if look.Magnitude > 0.01 then
				local rooms = math.floor(to.Magnitude / Config.CellSize + 0.5)
				local far = if rooms < 1 then "close" elseif rooms == 1 then "1 room" else `{rooms} rooms`
				top.Text ..= `   {Messages.arrow(to:Dot(look.Unit), to:Dot(side))} {player:GetAttribute("GoalName")}, {far}`
			end
		end
		top.Text ..= `   Mapped {math.floor(mapped.count * 100 / (Config.GridSize * Config.GridSize))}%`
		if mine == "hidden" then hint.Text = `Shh... {player:GetAttribute("HideLeft") or 0}s left. Press E to get out.` end
	end
	showEscape(mine)
end)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

local Config = require(ReplicatedStorage.Shared.Config)
local Maze = require(ReplicatedStorage.Shared.Maze)

local N, CELL, HEIGHT = Config.GridSize, Config.CellSize, Config.WallHeight
local BLACK = Color3.new(0, 0, 0)
local LOBBY = Vector3.new(0, 200, 0)

Lighting.Ambient = BLACK
Lighting.OutdoorAmbient = BLACK
Lighting.Brightness = 0
Lighting.ClockTime = 0
Lighting.GlobalShadows = true
Lighting.EnvironmentDiffuseScale = 0
Lighting.EnvironmentSpecularScale = 0

local function remote(name, class)
	local r = Instance.new(class or "RemoteEvent")
	r.Name = name
	r.Parent = ReplicatedStorage
	return r
end
local lookRemote = remote("Look", "UnreliableRemoteEvent")
local struggleRemote = remote("Struggle")

local state = Instance.new("Folder")
state.Name = "State"
state:SetAttribute("Phase", "waiting")
state:SetAttribute("Cells", 0)
state:SetAttribute("Result", "")
state.Parent = ReplicatedStorage

local function part(parent, size, position, kind)
	local p = Instance.new("Part")
	p.Anchored = true
	p.Size = size
	p.Position = position
	p.Color = BLACK
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if kind then p:SetAttribute("ScanKind", kind) end
	p.Parent = parent
	return p
end

-- Lobby: a lit ring high above the maze.
part(workspace, Vector3.new(40, 1, 40), LOBBY)
for _, side in { Vector3.new(20, 0, 0), Vector3.new(-20, 0, 0), Vector3.new(0, 0, 20), Vector3.new(0, 0, -20) } do
	local size = if side.X ~= 0 then Vector3.new(1, 8, 40) else Vector3.new(40, 8, 1)
	part(workspace, size, LOBBY + side + Vector3.new(0, 4, 0))
	local glow = part(workspace, size * Vector3.new(1, 0.04, 1), LOBBY + side * 0.97 + Vector3.new(0, 0.7, 0))
	glow.Material = Enum.Material.Neon
	glow.Color = Color3.fromRGB(0, 200, 255)
end
local spawnPad = Instance.new("SpawnLocation")
spawnPad.Anchored = true
spawnPad.Size = Vector3.new(8, 1, 8)
spawnPad.Position = LOBBY + Vector3.new(0, 0.6, 0)
spawnPad.Color = BLACK
spawnPad.Neutral = true
spawnPad.Parent = workspace

local function cellPosition(i)
	local x, y = Maze.coords(N, i)
	return Vector3.new((x - 0.5) * CELL, 0, (y - 0.5) * CELL)
end

local function cellAt(position)
	local x = math.clamp(math.floor(position.X / CELL) + 1, 1, N)
	local y = math.clamp(math.floor(position.Z / CELL) + 1, 1, N)
	return Maze.index(N, x, y)
end

local mapFolder, creatureFolder
local maze, stillers, pickups, exitPosition

local function buildStiller(cell)
	local model = Instance.new("Model")
	model.Name = "Stiller"
	local base = cellPosition(cell)
	local function piece(size, offset)
		local p = part(model, size, base + offset, "stiller")
		p.CanCollide = false
		return p
	end
	local torso = piece(Vector3.new(2.6, 3.4, 1.8), Vector3.new(0, 3.2, 0))
	piece(Vector3.new(1.8, 2.2, 1.6), Vector3.new(0, 6, 0))
	piece(Vector3.new(0.7, 4.6, 0.7), Vector3.new(-1.8, 2.8, 0))
	piece(Vector3.new(0.7, 4.6, 0.7), Vector3.new(1.8, 2.8, 0))
	piece(Vector3.new(1, 1.6, 1), Vector3.new(-0.7, 0.8, 0))
	piece(Vector3.new(1, 1.6, 1), Vector3.new(0.7, 0.8, 0))
	model.PrimaryPart = torso
	model.Parent = creatureFolder
	return { model = model, home = cell }
end

local function buildMap()
	if mapFolder then mapFolder:Destroy() end
	if creatureFolder then creatureFolder:Destroy() end
	mapFolder = Instance.new("Folder")
	mapFolder.Name = "Maze"
	mapFolder.Parent = workspace
	creatureFolder = Instance.new("Folder")
	creatureFolder.Name = "Creatures"
	creatureFolder.Parent = workspace

	local rng = Random.new()
	maze = Maze.generate(N, function(k) return rng:NextInteger(1, k) end, Config.ExtraOpenings)

	local span = N * CELL
	part(mapFolder, Vector3.new(span, 1, span), Vector3.new(span / 2, -0.5, span / 2), "floor")
	part(mapFolder, Vector3.new(span, 1, span), Vector3.new(span / 2, HEIGHT + 0.5, span / 2), "ceiling")

	local function wall(x, z, alongX)
		local size = if alongX then Vector3.new(CELL + 1, HEIGHT, 1) else Vector3.new(1, HEIGHT, CELL + 1)
		part(mapFolder, size, Vector3.new(x, HEIGHT / 2, z), "wall")
	end
	for i = 1, N * N do
		local x, y = Maze.coords(N, i)
		local centre = cellPosition(i)
		if x == 1 then wall(0, centre.Z, false) end
		if y == 1 then wall(centre.X, 0, true) end
		if x == N or not maze.open[i][i + 1] then wall(x * CELL, centre.Z, false) end
		if y == N or not maze.open[i][i + N] then wall(centre.X, y * CELL, true) end
	end

	local fromStart = Maze.distances(maze, 1)
	local far = {}
	for i = 2, N * N - 1 do
		if fromStart[i] >= 5 then table.insert(far, i) end
	end
	local function takeFar()
		if #far == 0 then return rng:NextInteger(2, N * N - 1) end
		return table.remove(far, rng:NextInteger(1, #far))
	end

	pickups = {}
	for _ = 1, Config.CellsNeeded do
		local p = part(mapFolder, Vector3.new(1.5, 2.5, 1.5), cellPosition(takeFar()) + Vector3.new(0, 2, 0), "power")
		p.CanCollide = false
		table.insert(pickups, p)
	end

	exitPosition = cellPosition(N * N) + Vector3.new(0, 4, 0)
	local door = part(mapFolder, Vector3.new(6, 8, 1), exitPosition, "exit")
	door.CanCollide = false

	stillers = {}
	for _ = 1, Config.StillerCount do
		table.insert(stillers, buildStiller(takeFar()))
	end
end

local data = {} -- per player

local function root(player)
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart")
end

local function status(player)
	return player:GetAttribute("Status") -- "lobby", "free", "grabbed"
end

local function teleport(player, position)
	local character = player.Character
	if character then character:PivotTo(CFrame.new(position)) end
end

local function setSpeed(player, speed)
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = speed
		humanoid.JumpPower = 0
		humanoid.JumpHeight = 0
	end
end

local function clearGrab(player)
	local r = root(player)
	if r then
		r.Anchored = false
		for _, child in r:GetChildren() do
			if child.Name == "Rescue" or child.Name == "Help" then child:Destroy() end
		end
	end
end

local function sendToLobby(player)
	clearGrab(player)
	player:SetAttribute("Status", "lobby")
	setSpeed(player, 16)
	teleport(player, LOBBY + Vector3.new(math.random(-8, 8), 5, math.random(-8, 8)))
end

local function release(player)
	clearGrab(player)
	player:SetAttribute("Status", "free")
	setSpeed(player, Config.PlayerSpeed)
	data[player].safeUntil = os.clock() + Config.RescueGrace
end

local function playersInMaze()
	local count = 0
	for _, p in Players:GetPlayers() do
		if status(p) ~= "lobby" then count += 1 end
	end
	return count
end

local function grab(player)
	local r = root(player)
	player:SetAttribute("Status", "grabbed")
	setSpeed(player, 0)
	r.Anchored = true
	local d = data[player]
	d.grabbedUntil = os.clock() + Config.GrabTimeout
	d.taps = 0
	player:SetAttribute("CanStruggle", playersInMaze() == 1 and not d.struggled)

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "Rescue"
	prompt.ActionText = "Pull free"
	prompt.ObjectText = player.DisplayName
	prompt.HoldDuration = Config.RescueHold
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = false
	prompt.Parent = r
	prompt.Triggered:Connect(function(helper)
		if helper ~= player and status(helper) == "free" and status(player) == "grabbed" then
			release(player)
		end
	end)

	local help = Instance.new("BillboardGui")
	help.Name = "Help"
	help.Size = UDim2.fromOffset(120, 30)
	help.StudsOffset = Vector3.new(0, 4, 0)
	help.AlwaysOnTop = true
	help.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.fromRGB(255, 150, 40)
	label.TextScaled = true
	label.Text = "HELP!"
	label.Parent = help
	help.Parent = r
end

lookRemote.OnServerEvent:Connect(function(player, look)
	local d = data[player]
	if d and typeof(look) == "Vector3" and math.abs(look.Magnitude - 1) < 0.05 then
		d.look = look
	end
end)

struggleRemote.OnServerEvent:Connect(function(player)
	local d = data[player]
	if not d or status(player) ~= "grabbed" or not player:GetAttribute("CanStruggle") then return end
	d.taps += 1
	if d.taps >= Config.StruggleTaps then
		d.struggled = true
		release(player)
	end
end)

local function addPlayer(player)
	data[player] = { safeUntil = 0, nextBlink = os.clock() + 12, taps = 0 }
	player:SetAttribute("Status", "lobby")
	player.CharacterAdded:Connect(function()
		-- Resetting your character never gets you out of a grab.
		player:SetAttribute("Status", "lobby")
		task.wait(0.2)
		if status(player) == "lobby" then sendToLobby(player) end
	end)
end
Players.PlayerAdded:Connect(addPlayer)
for _, player in Players:GetPlayers() do addPlayer(player) end
Players.PlayerRemoving:Connect(function(player) data[player] = nil end)

-- Is any free player looking at this Stiller?
local function watched(stiller)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { mapFolder, creatureFolder }
	for player, d in data do
		local head = player.Character and player.Character:FindFirstChild("Head")
		if status(player) == "free" and head and d.look and not player:GetAttribute("Blinking") then
			for _, height in { 3.2, 6 } do
				local target = stiller.model.PrimaryPart.Position + Vector3.new(0, height - 3.2, 0)
				local offset = target - head.Position
				if offset.Magnitude < Config.ScanRange and d.look:Dot(offset.Unit) > math.cos(math.rad(50)) then
					local hit = workspace:Raycast(head.Position, offset * 1.05, params)
					if hit and hit.Instance:IsDescendantOf(stiller.model) then return true end
				end
			end
		end
	end
	return false
end

local function moveStiller(stiller, dt)
	local position = stiller.model.PrimaryPart.Position
	local here = cellAt(position)

	local target, best = nil, math.huge
	local dist = Maze.distances(maze, here)
	for player, d in data do
		local r = root(player)
		if status(player) == "free" and r and os.clock() > d.safeUntil then
			local steps = dist[cellAt(r.Position)] or math.huge
			if steps < best then target, best = player, steps end
		end
	end
	if not target then return end

	local r = root(target)
	local goal = cellAt(r.Position)
	local aim
	if here == goal then
		aim = r.Position
	else
		-- Walk through room centres so it never cuts through a wall.
		local nextCell = Maze.nextStep(maze, here, goal)
		local centre = cellPosition(here)
		local toNext = cellPosition(nextCell) - centre
		local off = Vector3.new(position.X, 0, position.Z) - centre
		local sideways = off - toNext.Unit * off:Dot(toNext.Unit)
		aim = if sideways.Magnitude > 2 then centre else cellPosition(nextCell)
	end

	local flat = Vector3.new(aim.X, position.Y, aim.Z) - position
	if flat.Magnitude > 0.1 then
		local step = flat.Unit * math.min(flat.Magnitude, Config.StillerSpeed * dt)
		local newPosition = position + step
		stiller.model:PivotTo(CFrame.lookAt(newPosition, newPosition + flat.Unit))
	end

	local gap = r.Position - stiller.model.PrimaryPart.Position
	if here == goal and Vector3.new(gap.X, 0, gap.Z).Magnitude < Config.GrabRange then
		grab(target)
		-- It slips away to a far room after grabbing.
		local away = Maze.distances(maze, goal)
		local choices = {}
		for i = 1, N * N do
			if away[i] >= 6 then table.insert(choices, i) end
		end
		if #choices > 0 then
			local base = cellPosition(choices[math.random(#choices)])
			stiller.model:PivotTo(CFrame.new(base + Vector3.new(0, 3.2, 0)))
		end
	end
end

local function finish(result)
	state:SetAttribute("Result", result)
	state:SetAttribute("Phase", "waiting")
	for _, player in Players:GetPlayers() do
		if status(player) ~= "lobby" then sendToLobby(player) end
	end
end

local function startRound()
	buildMap()
	state:SetAttribute("Cells", 0)
	state:SetAttribute("Result", "")
	for player, d in data do
		if root(player) then
			d.struggled = false
			d.look = nil
			d.safeUntil = os.clock() + 8
			d.nextBlink = os.clock() + 12
			player:SetAttribute("Blinking", false)
			teleport(player, cellPosition(1) + Vector3.new(math.random(-3, 3), 4, math.random(-3, 3)))
			player:SetAttribute("Status", "free")
			setSpeed(player, Config.PlayerSpeed)
		end
	end
	state:SetAttribute("Phase", "playing")
end

RunService.Heartbeat:Connect(function(dt)
	if state:GetAttribute("Phase") ~= "playing" then return end
	local now = os.clock()
	local free, grabbed, escaped, canStruggle = 0, 0, false, false

	for player, d in data do
		local r = root(player)
		if status(player) == "free" and r then
			free += 1
			for i = #pickups, 1, -1 do
				if (pickups[i].Position - r.Position).Magnitude < 5 then
					pickups[i]:Destroy()
					table.remove(pickups, i)
					state:SetAttribute("Cells", state:GetAttribute("Cells") + 1)
				end
			end
			if #pickups == 0 and (exitPosition - r.Position).Magnitude < 6 then escaped = true end
			if now >= d.nextBlink then
				d.nextBlink = now + math.random(Config.BlinkEvery[1], Config.BlinkEvery[2])
				player:SetAttribute("Blinking", true)
				task.delay(Config.BlinkLength, function()
					if player.Parent then player:SetAttribute("Blinking", false) end
				end)
			end
		elseif status(player) == "grabbed" then
			grabbed += 1
			if player:GetAttribute("CanStruggle") then canStruggle = true end
			if now > d.grabbedUntil then sendToLobby(player) end
		end
	end

	-- The team only wins once nobody is left held.
	if escaped and grabbed == 0 then
		finish("You escaped together!")
		return
	end
	if free == 0 and not canStruggle then
		finish("The Stillers got everyone.")
		return
	end

	for _, stiller in stillers do
		if not watched(stiller) then moveStiller(stiller, dt) end
	end
end)

while true do
	task.wait(1)
	if state:GetAttribute("Phase") == "waiting" and #Players:GetPlayers() > 0 then
		task.wait(Config.Intermission)
		if #Players:GetPlayers() > 0 then startRound() end
	end
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

local Config = require(ReplicatedStorage.Shared.Config)
local Maze = require(ReplicatedStorage.Shared.Maze)
local Layout = require(ReplicatedStorage.Shared.Layout)
local Stamina = require(ReplicatedStorage.Shared.Stamina)
local StillerModel = require(ReplicatedStorage.Shared.StillerModel)
local Scenery = require(ReplicatedStorage.Shared.Scenery)
local Stages = require(ReplicatedStorage.Shared.Stages)
local Ship = require(ReplicatedStorage.Shared.Ship)
local Lobby = require(ReplicatedStorage.Shared.Lobby)
local Hiding = require(ReplicatedStorage.Shared.Hiding)
local Roles = require(ReplicatedStorage.Shared.Roles)
local Distress = require(ReplicatedStorage.Shared.Distress)
local Vault = require(ReplicatedStorage.Shared.Vault)
local Crack = require(ReplicatedStorage.Shared.Crack)
local Noise = require(ReplicatedStorage.Shared.Noise)
local Bag = require(ReplicatedStorage.Shared.Bag)
local Frozen = require(ReplicatedStorage.Shared.Frozen)
local Magic = require(ReplicatedStorage.Shared.Magic)
local Pickups = require(ReplicatedStorage.Shared.Pickups)
local WallArt = require(ReplicatedStorage.Shared.WallArt)
local Props = require(ReplicatedStorage.Shared.Props)
local SculptRay = require(ReplicatedStorage.Shared.SculptRay)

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

workspace.Gravity = Config.Gravity

local function remote(name, class)
	local r = Instance.new(class or "RemoteEvent")
	r.Name = name
	r.Parent = ReplicatedStorage
	return r
end
local lookRemote = remote("Look", "UnreliableRemoteEvent")
local struggleRemote = remote("Struggle")
local magicRemote = remote("Magic")
local foundRemote = remote("Found")
local voteRemote = remote("Vote")
local crewRemote = remote("Crew")
local runRemote = remote("Run")
local dotsRemote = remote("Dots")
local hideRemote = remote("Hide")
local scanRemote = remote("Scanning")

local state = Instance.new("Folder")
state.Name = "State"
state:SetAttribute("Phase", "waiting")
state:SetAttribute("Cells", 0)
state:SetAttribute("Result", "")
state:SetAttribute("Mode", Config.DefaultMode)
state:SetAttribute("NextMode", Config.DefaultMode)
local stageIndex = 1
local function showStage()
	local stage = Stages.List[stageIndex]
	state:SetAttribute("Stage", stageIndex)
	state:SetAttribute("StageName", stage.name)
	state:SetAttribute("Objective", stage.objective)
	state:SetAttribute("Needed", stage.needed)
end
showStage()
state:SetAttribute("Aboard", 0)
state:SetAttribute("CrewSize", 1)
state:SetAttribute("Launch", 0)
state:SetAttribute("Captain", "")
state:SetAttribute("Radio", "") -- the latest line on the radio
state:SetAttribute("Notice", "") -- the latest news for the whole crew
state:SetAttribute("Escape", 0) -- seconds left to reach the ship, 0 for no countdown, -1 for ready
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

local DECK = LOBBY + Lobby.Deck
local function plainPart(parent, size, position)
	return part(parent, size, position)
end

local spawnPad = Instance.new("SpawnLocation")
spawnPad.Anchored = true
spawnPad.Size = Vector3.new(8, 1, 8)
spawnPad.Position = LOBBY + Vector3.new(0, 0.6, 0)
spawnPad.Color = BLACK
spawnPad.Neutral = true
spawnPad.Parent = workspace

local rolePrompts = Lobby.build(workspace, plainPart, LOBBY)
Ship.build(workspace, plainPart, DECK)

-- All the monsters on show in the lobby, so you can study them safely.
for index, kind in StillerModel.Kinds do
	local spot = LOBBY + Vector3.new(({ -26, 26, 0 })[index], 0, -40)
	part(workspace, Vector3.new(6, 1.4, 6), spot + Vector3.new(0, 1, 0)).Color = Color3.fromRGB(80, 82, 78)
	local model = StillerModel.build(kind, workspace, spot + Vector3.new(0, 2.8, 0), plainPart)
	StillerModel.pose(model, true)
	if model:GetAttribute("Sculpt") then
		StillerModel.solid(model, SculptRay.decode(require(ReplicatedStorage.Shared.ShroudLobby)))
	end
	-- Turn to face the middle of the lobby.
	local pivot = model.PrimaryPart.Position
	model:PivotTo(CFrame.lookAt(pivot, Vector3.new(LOBBY.X, pivot.Y, LOBBY.Z)))
	local lamp = Instance.new("PointLight")
	lamp.Color = Color3.fromRGB(226, 214, 180)
	lamp.Range = 16
	lamp.Brightness = 1.4
	lamp.Parent = model.PrimaryPart
end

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
local GOAL_NAMES = { cells = "power cell", explorers = "explorer", beacons = "beacon" }
local maze, stillers, pickups, exitPosition, exitDoor
local pools, boards = {}, {}
local hidingPlaces = {} -- { model, room, inside, use }
local spareRooms = {} -- far from the start, with nothing standing in the middle
local distress, nextCall -- the explorer calling for help, and when the next call comes
local cracks = {} -- { centre, lid, use }
local vault -- { room, door, part }: a sealed room, or nil
local frozen = Frozen.new() -- Stillers held still by magic
local buildObjective, buildChimes
local mode = Config.Modes[Config.DefaultMode] -- the version being played

-- Real Stillers and harmless decoys share the same two shapes.
local function buildStatue(parent, base)
	local kind = StillerModel.Kinds[math.random(#StillerModel.Kinds)]
	return StillerModel.build(kind, parent, base, function(model, size, position)
		return part(model, size, position, "statue")
	end)
end

-- Asleep: arms down. Awake: arms reaching forward, and the scanner shows it red.
local function setAwake(stiller, awake, hunter)
	stiller.awake = awake
	stiller.hunter = hunter
	stiller.wakeAt = os.clock() + Config.WakeDelay
	for _, p in stiller.model:GetChildren() do
		p:SetAttribute("ScanKind", if awake then "stiller" else "statue")
	end
	StillerModel.pose(stiller.model, awake)
	if not awake then stiller.steps.Playing = false end
end

local function buildStiller(cell)
	local model = buildStatue(creatureFolder, cellPosition(cell))
	local steps = Instance.new("Sound")
	steps.Name = "Drag"
	steps.SoundId = Config.Sounds.StoneDrag.id
	steps.Looped = true
	steps.PlaybackSpeed = Config.Sounds.StoneDrag.speed
	steps.Volume = 2
	steps.RollOffMode = Enum.RollOffMode.InverseTapered
	steps.RollOffMinDistance = 8
	steps.RollOffMaxDistance = 80
	steps.Parent = model.PrimaryPart
	return { model = model, steps = steps, awake = false, wakeAt = 0 }
end

-- A curtained stone niche in one corner. It gives off no light.
local function buildHidingPlace(room, cornerIndex)
	local corner = Layout.corners()[cornerIndex]
	local base = cellPosition(room) + Vector3.new(corner[1], 0, corner[2])
	local front = -math.sign(corner[2]) -- the curtain faces the middle of the room
	local wide, tall = Layout.MaxObstacle, 7
	local model = Instance.new("Model")
	model.Name = "HidingPlace"
	model:SetAttribute("Open", true)
	model:SetAttribute("Room", room)
	local function piece(size, offset)
		return part(model, size, base + offset, "hide")
	end
	model.PrimaryPart = piece(Vector3.new(wide, tall, 0.3), Vector3.new(0, tall / 2, -front * (wide / 2 - 0.15)))
	piece(Vector3.new(0.3, tall, wide), Vector3.new(-wide / 2 + 0.15, tall / 2, 0))
	piece(Vector3.new(0.3, tall, wide), Vector3.new(wide / 2 - 0.15, tall / 2, 0))
	piece(Vector3.new(wide, 0.4, wide), Vector3.new(0, tall + 0.2, 0))
	-- The curtain is only cloth: you can always walk out through it.
	local curtain = piece(Vector3.new(wide - 0.6, tall - 0.4, 0.2), Vector3.new(0, tall / 2, front * (wide / 2 - 0.1)))
	curtain.CanCollide = false
	model.Parent = mapFolder
	table.insert(hidingPlaces, { model = model, room = room, inside = base + Vector3.new(0, 3, 0), use = Hiding.new() })
end

-- One obstacle from Props, turned by a quarter turn or three.
local function buildProp(prop, base, rng)
	local turn = CFrame.new(base) * CFrame.Angles(0, math.rad(90 * rng:NextInteger(0, 3)), 0)
	for _, piece in prop.pieces do
		local shape, x, y, z, w, h, d, lean = table.unpack(piece)
		local pillar = shape == "pillar" -- a cylinder lies along X, so stand it up
		local p = part(mapFolder, if pillar then Vector3.new(h, w, d) else Vector3.new(w, h, d), base, prop.kind)
		if pillar then p.Shape = Enum.PartType.Cylinder end
		if shape == "ball" then p.Shape = Enum.PartType.Ball end
		p.CFrame = turn * CFrame.new(x, y, z) * CFrame.Angles(0, 0, math.rad((lean or 0) + (if pillar then 90 else 0)))
	end
end

-- keep is the corner number to leave empty for a hiding place, or nil.
-- bare means nothing goes in the middle of the room.
local function decorate(i, rng, keep, bare)
	local x, y = Maze.coords(N, i)
	local zone = Layout.zone(N, x, y)
	local centre = cellPosition(i)
	local size = Layout.MaxObstacle
	local used = {} -- corners that already hold something
	for c, corner in Layout.corners() do
		if c == keep or rng:NextNumber() > 0.35 then continue end
		used[c] = true
		buildProp(Props.Zones[zone][rng:NextInteger(1, #Props.Zones[zone])], centre + Vector3.new(corner[1], 0, corner[2]), rng)
	end
	-- Low walls and broken columns in corners
	for c, corner in Layout.corners() do
		if c == keep or used[c] or rng:NextNumber() > 0.4 then continue end
		local base = centre + Vector3.new(corner[1], 0, corner[2])
		local height = rng:NextNumber(1.5, 3)
		if zone == 1 or zone == 2 then
			-- Rubble piles (3 small blocks)
			for i = 1, 3 do
				part(mapFolder, Vector3.new(1, 1, 1), base + Vector3.new((i - 2) * 1.2, 0.5, 0), "crate")
			end
		else
			-- Fallen columns (long, low) or low walls
			local alongX = rng:NextNumber() > 0.5
			local sizeX = if alongX then Layout.MaxObstacle else 1.2
			local sizeZ = if alongX then 1.2 else Layout.MaxObstacle
			part(mapFolder, Vector3.new(sizeX, height, sizeZ), base + Vector3.new(0, height / 2, 0), "crate")
		end
	end
	-- Stepping blocks in The Workshop (zone 4)
	if zone == 4 then
		for c, corner in Layout.corners() do
			if c == keep or used[c] or rng:NextNumber() > 0.3 then continue end
			local base = centre + Vector3.new(corner[1], 0, corner[2])
			-- One block 2.5 tall beside one 5 tall
			part(mapFolder, Vector3.new(1.7, 2.5, 2), base + Vector3.new(-0.85, 1.25, 0), "crate")
			part(mapFolder, Vector3.new(1.7, 5, 2), base + Vector3.new(0.85, 2.5, 0), "crate")
		end
	end
	if i == 1 or bare then return end
	local roll = rng:NextNumber()
	local hasSludge = false
	local hasBoard = false
	if zone == 3 and roll < 0.3 then
		local pool = part(mapFolder, Vector3.new(10, 0.2, 10), centre + Vector3.new(0, 0.1, 0), "sludge")
		pool.CanCollide = false
		table.insert(pools, pool.Position)
		hasSludge = true
	elseif zone == 2 and roll < 0.25 then
		local board = part(mapFolder, Vector3.new(5, 0.2, 5), centre + Vector3.new(0, 0.1, 0), "board")
		board.CanCollide = false
		table.insert(boards, { position = board.Position, readyAt = 0 })
		hasBoard = true
	end
	-- Hurdles across walkways (about 1 in 6 rooms, not with sludge or creaky board)
	if i ~= N * N and not hasSludge and not hasBoard and rng:NextNumber() < 1 / 6 then
		local alongX = rng:NextNumber() > 0.5
		local sizeX = if alongX then CELL - 1 else 1.2
		local sizeZ = if alongX then 1.2 else CELL - 1
		part(mapFolder, Vector3.new(sizeX, 1.2, sizeZ), centre + Vector3.new(0, 1.2, 0), "crate")
	end
end

local function buildLandmark(room, rng)
	local x, y = Maze.coords(N, room)
	local centre = cellPosition(room)
	local zone = Layout.zone(N, x, y)

	-- Build a landmark in one of the corners
	local corner = Layout.corners()[rng:NextInteger(1, #Layout.corners())]
	local base = centre + Vector3.new(corner[1], 0, corner[2])

	if zone == 1 then
		-- The Gallery: Broken fountain
		local size = rng:NextNumber(2, 3)
		part(mapFolder, Vector3.new(size, 1, size), base + Vector3.new(0, 0.5, 0), "wall1")
		part(mapFolder, Vector3.new(size - 0.5, 1, size - 0.5), base + Vector3.new(0, 1.5, 0), "wall1")
		part(mapFolder, Vector3.new(size - 1, 1, size - 1), base + Vector3.new(0, 2.5, 0), "wall1")
	elseif zone == 2 then
		-- The Overgrowth: Tall broken column with vines
		local height = rng:NextNumber(4, 7)
		local width = rng:NextNumber(1, 2)
		part(mapFolder, Vector3.new(width, height, width), base + Vector3.new(0, height / 2, 0), "hedge")
	elseif zone == 3 then
		-- The Flooded Vault: Waterlogged pillar
		local height = rng:NextNumber(3, 5)
		part(mapFolder, Vector3.new(2, height, 2), base + Vector3.new(0, height / 2, 0), "wall3")
		-- Add some water level marker
		part(mapFolder, Vector3.new(2.5, 0.2, 2.5), base + Vector3.new(0, height / 2 - 1, 0), "sludge")
	else
		-- The Workshop: Broken clock or machinery
		local size = rng:NextNumber(2, 3)
		part(mapFolder, Vector3.new(size, 1, size), base + Vector3.new(0, 0.5, 0), "crate")
		part(mapFolder, Vector3.new(size - 0.5, 3, size - 0.5), base + Vector3.new(0, 2, 0), "crate")
		-- Clock hands
		part(mapFolder, Vector3.new(4, 0.2, 0.3), base + Vector3.new(0, 3.5, 0), "crate")
		part(mapFolder, Vector3.new(0.3, 2.5, 0.3), base + Vector3.new(0, 3.5, 0), "crate")
	end
end

local data = {} -- per player

local function isFree(player)
	return data[player] ~= nil and player:GetAttribute("Status") == "free"
end

local function done(objective)
	local index = table.find(pickups, objective)
	if not index then return false end
	table.remove(pickups, index)
	state:SetAttribute("Cells", state:GetAttribute("Cells") + 1)
	return true
end

local wakeNear -- defined with the Stiller code below
local lit

local function addPrompt(target, action, seconds, onDone)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = action
	prompt.HoldDuration = seconds
	prompt.MaxActivationDistance = 9
	prompt.RequiresLineOfSight = false
	prompt.Parent = target
	prompt.Triggered:Connect(function(player)
		if isFree(player) then
			prompt.Enabled = false
			onDone(player)
		end
	end)
end

-- onFreed is for an explorer who is not one of the crew's objectives.
function buildObjective(kind, centre, onFreed) -- declared near the top
	local model = Instance.new("Model")
	model.Name = "Objective"
	model.Parent = mapFolder
	local function piece(size, offset, colour, material)
		local p = part(model, size, centre + offset, "power")
		p.Color = colour
		p.Material = material or Enum.Material.Slate
		p.CanCollide = false
		return p
	end
	local amber, suit = Color3.fromRGB(236, 200, 130), Color3.fromRGB(150, 140, 112)
	local objective = { model = model, kind = kind }
	if kind == "cells" then
		objective.main = piece(Vector3.new(1.5, 2.5, 1.5), Vector3.new(0, 2, 0), suit)
	elseif kind == "explorers" then
		objective.main = piece(Vector3.new(1.8, 2.2, 1), Vector3.new(0, 2.8, 0), suit)
		piece(Vector3.new(1.3, 1.3, 1.3), Vector3.new(0, 4.6, 0), suit)
		piece(Vector3.new(0.7, 1.8, 0.7), Vector3.new(-0.5, 0.9, 0), suit)
		piece(Vector3.new(0.7, 1.8, 0.7), Vector3.new(0.5, 0.9, 0), suit)
		piece(Vector3.new(1.4, 1.6, 0.6), Vector3.new(0, 2.9, 0.9), suit, Enum.Material.Metal)
		addPrompt(objective.main, "Free explorer", 3, function(player)
			if onFreed then
				model:Destroy()
				onFreed(player)
			elseif done(objective) then
				model:Destroy()
			end
		end)
	else
		objective.main = piece(Vector3.new(1.2, 5, 1.2), Vector3.new(0, 2.5, 0), suit, Enum.Material.Metal)
		local lamp = piece(Vector3.new(1.8, 1.8, 1.8), Vector3.new(0, 5.8, 0), suit, Enum.Material.Metal)
		addPrompt(objective.main, "Light beacon", 5, function(player)
			if not done(objective) then return end
			lamp.Color = amber
			lamp.Material = Enum.Material.Neon
			local light = Instance.new("PointLight")
			light.Color, light.Range, light.Brightness = amber, 24, 1.5
			light.Parent = lamp
			-- The clang carries: nearby Stillers wake.
			wakeNear(player, centre)
		end)
	end
	return objective
end

-- The round can be won without ringing a single one.
function buildChimes(rooms) -- declared near the top
	local rung = 0
	local function stone(model, size, position, kind)
		local p = part(model, size, position, kind)
		p.Material = Enum.Material.Slate
		p.CanCollide = false
		return p
	end
	local function openVault()
		vault.part:Destroy()
		-- Built only now, so nobody can reach it through the wall.
		local centre = cellPosition(vault.room)
		local model = Instance.new("Model")
		model.Name = "Relic"
		model.Parent = mapFolder
		stone(model, Vector3.new(2.4, 2, 2.4), centre + Vector3.new(0, 1, 0), "relic")
		local lantern = stone(model, Vector3.new(1.2, 1.8, 1.2), centre + Vector3.new(0, 2.9, 0), "relic")
		stone(model, Vector3.new(1.6, 0.3, 1.6), centre + Vector3.new(0, 3.95, 0), "relic")
		addPrompt(lantern, "Look closer", 1, function() state:SetAttribute("Notice", Vault.Relic) end)
	end
	for _, room in rooms do
		local centre = cellPosition(room)
		local model = Instance.new("Model")
		model.Name = "Chime"
		model.Parent = mapFolder
		for _, side in { -1, 1 } do
			stone(model, Vector3.new(0.5, 6, 0.5), centre + Vector3.new(side * 1.6, 3, 0), "chime")
		end
		stone(model, Vector3.new(4, 0.5, 0.6), centre + Vector3.new(0, 6.2, 0), "chime")
		local bell = stone(model, Vector3.new(1.3, 2.6, 1.3), centre + Vector3.new(0, 4.4, 0), "chime")
		addPrompt(bell, "Ring chime", 1, function(player)
			rung += 1
			local sound = Instance.new("Sound")
			sound.SoundId = "rbxasset://sounds/electronicpingshort.wav"
			sound.PlaybackSpeed = 0.4 + rung * 0.08
			sound.RollOffMaxDistance = 120
			sound.Parent = bell
			sound:Play()
			state:SetAttribute("Notice", Vault.line(rung, #rooms))
			if rung == #rooms then openVault() end
			wakeNear(player, centre) -- does nothing when there are no Stillers
		end)
	end
end

-- A room's floor with a shallow hole in the middle, covered by a cracked lid.
local function buildCrackRoom(room)
	local centre = cellPosition(room)
	local size, depth = Config.Crack.Size, Config.Crack.Depth
	local side, thick = (CELL - size) / 2, depth + 1
	for _, way in { -1, 1 } do
		local offset = way * (size + side) / 2
		part(mapFolder, Vector3.new(CELL, thick, side), centre + Vector3.new(0, -thick / 2, offset), "floor")
		part(mapFolder, Vector3.new(side, thick, size), centre + Vector3.new(offset, -thick / 2, 0), "floor")
	end
	part(mapFolder, Vector3.new(size, 1, size), centre + Vector3.new(0, -depth - 0.5, 0), "floor")
	local lid = part(mapFolder, Vector3.new(size, 0.5, size), centre + Vector3.new(0, -0.25, 0), "crack")
	table.insert(cracks, { centre = centre, lid = lid, use = Crack.new() })
end

-- One slab, or strips that leave gaps for the rooms with a cracked floor.
local function buildFloor(cracked)
	local span = N * CELL
	if next(cracked) == nil then
		part(mapFolder, Vector3.new(span, 1, span), Vector3.new(span / 2, -0.5, span / 2), "floor")
		return
	end
	for y = 1, N do
		local from = 1 -- first room of the strip being measured
		for x = 1, N + 1 do
			local room = if x <= N then Maze.index(N, x, y) else nil
			if room and not cracked[room] then continue end
			if x > from then
				part(mapFolder, Vector3.new((x - from) * CELL, 1, CELL),
					Vector3.new((from + x - 2) / 2 * CELL, -0.5, (y - 0.5) * CELL), "floor")
			end
			from = x + 1
			if room then buildCrackRoom(room) end
		end
	end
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
	pools, boards, hidingPlaces, cracks = {}, {}, {}, {}

	local rng = Random.new()
	maze = Maze.generate(N, function(k) return rng:NextInteger(1, k) end, Config.ExtraOpenings)

	local fromStart = Maze.distances(maze, 1)
	local far = {}
	for i = 2, N * N - 1 do
		if fromStart[i] >= 4 then table.insert(far, i) end
	end
	local function takeFar()
		if #far == 0 then return rng:NextInteger(2, N * N - 1) end
		return table.remove(far, rng:NextInteger(1, #far))
	end

	local hideCorner = Hiding.rooms(N, #Layout.corners(), Config.Hiding.OneIn, function(k) return rng:NextInteger(1, k) end)

	-- Rooms with nothing extra in the middle.
	local bare = {}
	vault = nil
	if mode.Chimes > 0 then
		local ends = {}
		for _, e in Vault.deadEnds(maze) do
			if table.find(far, e.room) and not hideCorner[e.room] then table.insert(ends, e) end
		end
		if #ends > 0 then
			vault = ends[rng:NextInteger(1, #ends)]
			table.remove(far, table.find(far, vault.room))
			bare[vault.room] = true
		end
	end

	-- Never the start or exit, never with a hiding place, and nothing else goes there.
	local cracked = {}
	for _ = 1, mode.Cracks do
		local rooms = {}
		for _, room in far do
			if not hideCorner[room] then table.insert(rooms, room) end
		end
		if #rooms == 0 then break end
		local room = rooms[rng:NextInteger(1, #rooms)]
		table.remove(far, table.find(far, room))
		cracked[room], bare[room] = true, true
	end

	local span = N * CELL
	buildFloor(cracked)
	part(mapFolder, Vector3.new(span, 1, span), Vector3.new(span / 2, HEIGHT + 0.5, span / 2), "ceiling")

	local function wall(x, z, alongX, zone)
		local size = if alongX then Vector3.new(CELL + 1, HEIGHT, 1) else Vector3.new(1, HEIGHT, CELL + 1)
		part(mapFolder, size, Vector3.new(x, HEIGHT / 2, z), "wall" .. zone)
		if rng:NextInteger(1, WallArt.OneIn) ~= 1 then return end
		-- On one face of the wall. Outer walls always face into the maze.
		local across = if alongX then z else x
		local face = if across <= 0 then 1 elseif across >= N * CELL then -1 else rng:NextInteger(0, 1) * 2 - 1
		local out = face * (0.5 + WallArt.Thick / 2)
		for _, box in WallArt.Pieces[rng:NextInteger(1, #WallArt.Pieces)].boxes do
			local art = part(mapFolder,
				if alongX then Vector3.new(box[3], box[4], WallArt.Thick) else Vector3.new(WallArt.Thick, box[4], box[3]),
				if alongX then Vector3.new(x + box[1], box[2], z + out) else Vector3.new(x + out, box[2], z + box[1]), "art")
			art.CanCollide = false
		end
	end
	for i = 1, N * N do
		local x, y = Maze.coords(N, i)
		local centre = cellPosition(i)
		local zone = Layout.zone(N, x, y)
		if x == 1 then wall(0, centre.Z, false, zone) end
		if y == 1 then wall(centre.X, 0, true, zone) end
		if x == N or not maze.open[i][i + 1] then wall(x * CELL, centre.Z, false, zone) end
		if y == N or not maze.open[i][i + N] then wall(centre.X, y * CELL, true, zone) end
		decorate(i, rng, hideCorner[i], bare[i])
		if hideCorner[i] then buildHidingPlace(i, hideCorner[i]) end
		Scenery.decorate(mapFolder, part, centre, HEIGHT, zone, i, rng)
	end

	pickups = {}
	local stage = Stages.List[stageIndex]
	for _ = 1, stage.needed do
		table.insert(pickups, buildObjective(stage.kind, cellPosition(takeFar())))
	end

	if vault then
		local inside, outside = cellPosition(vault.room), cellPosition(vault.door)
		local size = if inside.X == outside.X then Vector3.new(CELL, HEIGHT, 1) else Vector3.new(1, HEIGHT, CELL)
		vault.part = part(mapFolder, size, (inside + outside) / 2 + Vector3.new(0, HEIGHT / 2, 0), "vault")
		local rooms = {}
		for _ = 1, mode.Chimes do table.insert(rooms, takeFar()) end
		buildChimes(rooms)
	end

	exitPosition = cellPosition(N * N) + Vector3.new(0, 4, 0)
	local door = part(mapFolder, Vector3.new(6, 8, 1), exitPosition, "exit")
	exitDoor = door
	door.CanCollide = false

	-- Build landmarks in each zone
	local landmarkRooms = {}
	for zone = 1, 4 do
		local candidates = {}
		for i = 2, N * N - 1 do
			local x, y = Maze.coords(N, i)
			if Layout.zone(N, x, y) == zone and not hideCorner[i] then
				table.insert(candidates, i)
			end
		end
		if #candidates > 0 then
			table.insert(landmarkRooms, candidates[rng:NextInteger(1, #candidates)])
		end
	end

	for _, room in landmarkRooms do
		buildLandmark(room, rng)
	end

	for _ = 1, mode.Decoys do
		buildStatue(mapFolder, cellPosition(takeFar()))
	end
	stillers = {}
	for _ = 1, mode.Stillers do
		table.insert(stillers, buildStiller(takeFar()))
	end
	spareRooms = far
end

local function root(player)
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart")
end

local function status(player)
	return player:GetAttribute("Status") -- "lobby", "free", "grabbed", "hidden"
end

local function teleport(player, position)
	local character = player.Character
	if character then character:PivotTo(CFrame.new(position)) end
end

local function setSpeed(player, speed)
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = speed
		humanoid.UseJumpPower = false
		humanoid.JumpHeight = if speed > 0 then Config.JumpHeight else 0
	end
end

local function clearGrab(player)
	local r = root(player)
	if r then
		r.Anchored = false
		for _, child in r:GetChildren() do
			if child.Name == "Rescue" or child.Name == "QuickRescue" or child.Name == "Help" then child:Destroy() end
		end
	end
end

-- Frees the hiding place. With back, the player also returns to where they stood.
local function leaveHiding(player, back)
	local d = data[player]
	local place = d and d.hidingPlace
	if not place then return end
	local now = os.clock()
	Hiding.leave(place.use, now, Config.Hiding.Cooldown)
	d.hidingPlace = nil
	player:SetAttribute("HideLeft", 0)
	local r = root(player)
	-- Move first and let go after, or the player's own device can put them back inside.
	if back then teleport(player, d.hidFrom) end
	if r then r.Anchored = false end
	if back then
		player:SetAttribute("Status", "free")
		setSpeed(player, Config.PlayerSpeed)
		d.safeUntil = math.max(d.safeUntil, now + Config.Hiding.LeaveGrace)
	end
end

local function sendToLobby(player)
	leaveHiding(player)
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
	local consume = game:GetService("ServerStorage"):FindFirstChild("ConsumeItem")
	if consume and (player:GetAttribute("Item_ward") or 0) > 0 and not data[player].warded then
		data[player].warded = true
		data[player].safeUntil = os.clock() + Config.RescueGrace
		consume:Fire(player, "ward")
		return
	end
	player:SetAttribute("Status", "grabbed")
	setSpeed(player, 0)
	r.Anchored = true
	local d = data[player]
	d.grabbedUntil = os.clock() + mode.GrabTimeout
	d.taps = 0
	player:SetAttribute("CanStruggle", playersInMaze() == 1 and not d.struggled)

	-- Medics get their own, quicker prompt. Each player's screen shows only the right one,
	-- and the server checks the helper really is a Medic.
	local function rescuePrompt(name, seconds, medicOnly)
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = name
		prompt.ActionText = "Pull free"
		prompt.ObjectText = player.DisplayName
		prompt.HoldDuration = seconds
		prompt.MaxActivationDistance = 8
		prompt.RequiresLineOfSight = false
		prompt.Parent = r
		prompt.Triggered:Connect(function(helper)
			if medicOnly and helper:GetAttribute("CrewRole") ~= "medic" then return end
			if helper ~= player and status(helper) == "free" and status(player) == "grabbed" then
				release(player)
			end
		end)
	end
	rescuePrompt("Rescue", Config.RescueHold, false)
	rescuePrompt("QuickRescue", Roles.value("medic", "RescueHold", Config.RescueHold), true)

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

---------------------------------------------------------------- the magic bag

local function showBag(player, bag)
	for _, item in Magic.List do
		player:SetAttribute("Magic_" .. item.key, Bag.count(bag, item.key))
	end
end

-- Is there anything left that could get this player out of a grab?
local function canEscape(d)
	for _, item in Magic.List do
		if item.escapes and d.bag and Bag.count(d.bag, item.key) > 0 then return true end
	end
	return false
end

-- Ice: a cold light and frost, so a frozen Stiller can be seen in the dark.
local function frost(stiller, seconds)
	local body = stiller.model.PrimaryPart
	for _, child in body:GetChildren() do
		if child.Name == "Ice" then child:Destroy() end
	end
	local light = Instance.new("PointLight")
	light.Name = "Ice"
	light.Color, light.Range, light.Brightness = Color3.fromRGB(130, 215, 255), 14, 2
	light.Parent = body
	local sparkle = Instance.new("ParticleEmitter")
	sparkle.Name = "Ice"
	sparkle.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparkle.Color = ColorSequence.new(Color3.fromRGB(200, 240, 255))
	sparkle.LightInfluence = 0
	sparkle.Size = NumberSequence.new(0.5, 0)
	sparkle.Lifetime = NumberRange.new(0.6, 1.4)
	sparkle.Speed = NumberRange.new(0.5, 2)
	sparkle.SpreadAngle = Vector2.new(180, 180)
	sparkle.Rate = 40
	sparkle.Parent = body
	local debris = game:GetService("Debris")
	debris:AddItem(light, seconds)
	debris:AddItem(sparkle, seconds)
end

magicRemote.OnServerEvent:Connect(function(player, key)
	local d, r = data[player], root(player)
	if not d or not r or not d.bag or type(key) ~= "string" or state:GetAttribute("Phase") ~= "playing" then return end
	local now = os.clock()
	local grabbed = status(player) == "grabbed"
	if not grabbed and status(player) ~= "free" then return end
	local item = Bag.use(d.bag, key, grabbed, now)
	if not item then return end
	showBag(player, d.bag)

	local list = {}
	for _, stiller in stillers do
		local at = stiller.model.PrimaryPart.Position
		table.insert(list, { id = stiller, x = at.X, z = at.Z })
	end
	for _, stiller in Frozen.near(list, r.Position.X, r.Position.Z, item.radius) do
		Frozen.freeze(frozen, stiller, now, item.freeze)
		stiller.steps.Playing = false
		frost(stiller, frozen.expiry[stiller] - now)
	end

	if grabbed then release(player) end
	if item.hide > 0 then
		d.safeUntil = math.max(d.safeUntil, now + Config.RescueGrace + item.hide)
	end
	magicRemote:FireClient(player, if grabbed then `{item.name} broke you free. Run!` else `{item.name}! Frozen solid.`)
end)

-- Magic items lying in the maze, glowing so you can spot them.
local LOOT = { "cloak", "salt", "bell", "salt", "bell" }
local COLOURS = { salt = Color3.fromRGB(235, 240, 255), bell = Color3.fromRGB(110, 205, 255),
	cloak = Color3.fromRGB(190, 130, 255) }

local function placeMagic()
	if mode.Stillers == 0 then return end
	local blocked = { [1] = true, [cellAt(exitPosition)] = true }
	if vault then blocked[vault.room] = true end
	local rooms = Pickups.rooms(N * N, blocked, #LOOT, function(n) return math.random(n) end)
	for i, room in rooms do
		local item = Magic.get(LOOT[i])
		local shard = part(mapFolder, Vector3.new(0.8, 1.3, 0.8), cellPosition(room) + Vector3.new(3, 1.6, -3))
		shard.Color, shard.Material, shard.CanCollide = COLOURS[item.key], Enum.Material.Neon, false
		shard.CFrame *= CFrame.Angles(0.4, i, 0.4)
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness = shard.Color, 9, 1.5
		light.Parent = shard
		addPrompt(shard, `Take {item.name}`, 0.5, function(player)
			local d = data[player]
			if d and d.bag and Bag.add(d.bag, item.key) then
				showBag(player, d.bag)
				magicRemote:FireClient(player, `{item.name}: {item.about}`)
				shard:Destroy()
			else
				magicRemote:FireClient(player, `Your bag has no room for another {item.name}.`)
				local prompt = shard:FindFirstChildOfClass("ProximityPrompt")
				if prompt then prompt.Enabled = true end
			end
		end)
	end
end

-- "Role" is what a player asked for at the camp. "CrewRole" is what they have in this crew.
for key, prompt in rolePrompts do
	prompt.Triggered:Connect(function(player)
		if not data[player] or status(player) ~= "lobby" then return end
		player:SetAttribute("Role", if player:GetAttribute("Role") == key then "" else key)
	end)
end

-- A Scout scans, wakes and freezes things from further away.
local function scanRange(player)
	return Config.ScanRange * Roles.value(player:GetAttribute("CrewRole"), "ScanRange", 1)
end

-- Only a "free" player can be hunted, grabbed, freeze a Stiller or share dots,
-- so changing the status to "hidden" switches all of that off.
hideRemote.OnServerEvent:Connect(function(player, action, model)
	local d, r = data[player], root(player)
	if not d or not r or state:GetAttribute("Phase") ~= "playing" then return end
	if action == "leave" then
		if status(player) == "hidden" then leaveHiding(player, true) end
		return
	end
	if status(player) ~= "free" then return end
	for _, place in hidingPlaces do
		if place.model ~= model then continue end
		local distance = (place.inside - r.Position).Magnitude
		if action == "found" and distance <= scanRange(player) + 10 then
			place.use.found[player] = true
		elseif action == "enter" and distance <= Config.Hiding.Range + 2 and cellAt(r.Position) == place.room
			and Hiding.enter(place.use, player, os.clock(), Config.Hiding.MaxSeconds) then
			d.hidingPlace, d.hidFrom = place, r.Position
			place.model:SetAttribute("Open", false)
			player:SetAttribute("Status", "hidden")
			player:SetAttribute("Running", false)
			player:SetAttribute("HideLeft", Config.Hiding.MaxSeconds)
			setSpeed(player, 0)
			teleport(player, place.inside)
			r.Anchored = true
		end
		return
	end
end)

local function addPlayer(player)
	data[player] = { safeUntil = 0, nextBlink = os.clock() + 12, taps = 0, stamina = Stamina.new(), wantsRun = false, noise = Noise.new() }
	player.DevEnableMouseLock = false -- Shift is for running
	player:SetAttribute("Status", "lobby")
	player.CharacterAdded:Connect(function()
		leaveHiding(player)
		-- Resetting your character never gets you out of a grab.
		player:SetAttribute("Status", "lobby")
		task.wait(0.2)
		if status(player) == "lobby" then sendToLobby(player) end
	end)
end
Players.PlayerAdded:Connect(addPlayer)
for _, player in Players:GetPlayers() do addPlayer(player) end
Players.PlayerRemoving:Connect(function(player)
	leaveHiding(player)
	data[player] = nil
end)

-- Is this player (or, with no player given, any free player) looking at it?
local function watched(stiller, only)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { mapFolder, creatureFolder }
	for player, d in data do
		local head = player.Character and player.Character:FindFirstChild("Head")
		if (not only or player == only) and status(player) == "free" and head and d.look and not player:GetAttribute("Blinking") then
			for _, height in { 3.2, 6 } do
				local target = stiller.model.PrimaryPart.Position + Vector3.new(0, height - 3.2, 0)
				local offset = target - head.Position
				if offset.Magnitude < scanRange(player) and d.look:Dot(offset.Unit) > math.cos(math.rad(50)) then
					local hit = workspace:Raycast(head.Position, offset * 1.05, params)
					if hit and hit.Instance:IsDescendantOf(stiller.model) then return true end
				end
			end
		end
	end
	return false
end

-- A player's scanner touched a statue. Check they really can see it.
foundRemote.OnServerEvent:Connect(function(player, model)
	if state:GetAttribute("Phase") ~= "playing" or not data[player] then return end
	for _, stiller in stillers do
		if stiller.model == model and not stiller.awake and watched(stiller, player) then
			setAwake(stiller, true, player)
		end
	end
end)

local function canBeHunted(player)
	return status(player) == "free" and root(player) ~= nil and os.clock() > data[player].safeUntil
end

local function moveStiller(stiller, dt)
	local position = stiller.model.PrimaryPart.Position
	local here = cellAt(position)
	local dist = Maze.distances(maze, here)

	-- It prefers whoever found it, then whoever is closest.
	local target, best = nil, math.huge
	if stiller.hunter and data[stiller.hunter] and canBeHunted(stiller.hunter) then
		target = stiller.hunter
		best = dist[cellAt(root(target).Position)]
	else
		for player in data do
			if canBeHunted(player) then
				local steps = dist[cellAt(root(player).Position)]
				if steps < best then target, best = player, steps end
			end
		end
	end
	if not target then
		stiller.steps.Playing = false
		return
	end
	if best > Config.GiveUpSteps then
		setAwake(stiller, false)
		return
	end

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
		local step = flat.Unit * math.min(flat.Magnitude, mode.StillerSpeed * dt)
		local newPosition = position + step
		stiller.model:PivotTo(CFrame.lookAt(newPosition, newPosition + flat.Unit))
		stiller.steps.Playing = true
	end

	local gap = r.Position - stiller.model.PrimaryPart.Position
	if here == goal and Vector3.new(gap.X, 0, gap.Z).Magnitude < Config.GrabRange then
		grab(target)
		-- It slips away and goes back to sleep somewhere new.
		local away = Maze.distances(maze, goal)
		local choices = {}
		for i = 1, N * N do
			if away[i] >= 6 and not (vault and vault.room == i) then table.insert(choices, i) end
		end
		setAwake(stiller, false)
		if #choices > 0 then
			local base = cellPosition(choices[math.random(#choices)])
			stiller.model:PivotTo(CFrame.new(base + Vector3.new(0, 3.2, 0)))
		end
	end
end

function wakeNear(player, position)
	if #stillers == 0 then return end
	player:SetAttribute("Creak", os.clock())
	local near = Maze.distances(maze, cellAt(position))
	for _, stiller in stillers do
		if not stiller.awake and near[cellAt(stiller.model.PrimaryPart.Position)] <= Config.NoiseSteps then
			setAwake(stiller, true, player)
		end
	end
end

-- Sludge slows you down. Creaky boards wake the Stillers nearby.
local function checkFloor(player, position, now, dt)
	local speed = Config.PlayerSpeed
	for _, pool in pools do
		if math.abs(position.X - pool.X) < 5 and math.abs(position.Z - pool.Z) < 5 and position.Y < 4.5 then
			speed = Config.SlowSpeed
		end
	end
	-- Climbing about in a hole is slow.
	for _, crack in cracks do
		if crack.use.broken and position.Y < 2 and math.abs(position.X - crack.centre.X) < Config.Crack.Size / 2
			and math.abs(position.Z - crack.centre.Z) < Config.Crack.Size / 2 then
			speed = Config.SlowSpeed
		end
	end
	-- The server owns the run meter, so nobody can run forever.
	local d = data[player]
	local velocity = root(player).AssemblyLinearVelocity
	local moving = Vector3.new(velocity.X, 0, velocity.Z).Magnitude > 2
	local slowed = speed == Config.SlowSpeed
	if (player:GetAttribute("TonicUntil") or 0) > workspace:GetServerTimeNow() then d.stamina = Stamina.new() end
	local running = Stamina.step(d.stamina, d.wantsRun and not slowed, moving, dt)
	if running then speed = Config.RunSpeed end
	player:SetAttribute("Running", running)
	player:SetAttribute("Stamina", math.floor(d.stamina.energy * 50 + 0.5) / 50)

	local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then humanoid.WalkSpeed = speed end

	for _, board in boards do
		local flat = Vector3.new(position.X - board.position.X, 0, position.Z - board.position.Z)
		if #stillers > 0 and now > board.readyAt and flat.Magnitude < 3 and position.Y < 4.5 then
			board.readyAt = now + 8
			wakeNear(player, position)
		end
	end
end

-- Nobody gets hurt: you drop into a shallow hole and the noise wakes Stillers nearby.
local function checkCracks(dt)
	for _, crack in cracks do
		if crack.use.broken then continue end
		local on = {}
		for player in data do
			local r = root(player)
			if r and status(player) == "free" and r.Position.Y < 4.5
				and math.abs(r.Position.X - crack.centre.X) < Config.Crack.Size / 2
				and math.abs(r.Position.Z - crack.centre.Z) < Config.Crack.Size / 2 then
				table.insert(on, player)
			end
		end
		local event = Crack.step(crack.use, #on > 0, dt, Config.Crack.Seconds)
		if event == "warn" then
			for _, player in on do player:SetAttribute("Cracking", os.clock()) end
		elseif event == "break" then
			crack.lid:Destroy()
			for _, player in on do wakeNear(player, crack.centre) end
		end
	end
end

-- The player's game says when it is scanning. The server keeps the meter.
scanRemote.OnServerEvent:Connect(function(player, what)
	local d = data[player]
	if not d then return end
	if what == "sweep" then
		local now = os.clock()
		if status(player) ~= "free" or now < (d.nextSweep or 0) then return end
		d.nextSweep = now + 3.5
		Noise.sweep(d.noise, mode.Noise, Config.Noise)
	else
		d.scanning = what == true
	end
end)

local function listen(player, d, now, dt)
	local scanning = status(player) == "free" and (d.scanning or now < (d.heardUntil or 0))
	local heard = Noise.step(d.noise, scanning, dt, mode.Noise, Config.Noise)
	player:SetAttribute("Noise", math.floor(d.noise.level * 20 + 0.5) / 20)
	local r = root(player)
	if not heard or not r then return end
	-- The nearest sleeper wakes, but never one right beside you.
	local steps = Maze.distances(maze, cellAt(r.Position))
	local nearest, best = nil, Config.Noise.WakeSteps + 1
	for _, stiller in stillers do
		local away = steps[cellAt(stiller.model.PrimaryPart.Position)]
		if not stiller.awake and away >= Config.Noise.MinSteps and away < best then nearest, best = stiller, away end
	end
	if nearest then setAwake(nearest, true, player) end
	player:SetAttribute("TooLoud", if nearest then os.clock() else -os.clock())
end

local function endDistress()
	if distress then distress.objective.model:Destroy() end
	distress, nextCall = nil, nil
	for _, player in Players:GetPlayers() do player:SetAttribute("Signal", "") end
end

-- Helping never counts towards the crew's objectives, and ignoring a call costs nothing.
local function startDistress(now)
	local function blocked(room)
		for player in data do
			local r = root(player)
			if r and status(player) ~= "lobby" and Maze.distances(maze, cellAt(r.Position))[room] < Config.Distress.MinSteps then return true end
		end
		for _, stiller in stillers do
			if cellAt(stiller.model.PrimaryPart.Position) == room then return true end
		end
		return false
	end
	local room = Distress.choose(spareRooms, blocked, function(k) return math.random(k) end)
	if not room then
		nextCall = now + 10
		return
	end
	nextCall = nil
	local caller = Distress.Callers[math.random(#Distress.Callers)]
	local objective = buildObjective("explorers", cellPosition(room), function()
		endDistress()
		if mode.Battery then
			-- The same signal the store's Spare Battery uses.
			for _, player in Players:GetPlayers() do
				if status(player) ~= "lobby" then
					player:SetAttribute("Refill", (player:GetAttribute("Refill") or 0) + 1)
				end
			end
			state:SetAttribute("Radio", `{caller.name}: Thank you! Here, full batteries for everyone.`)
		else
			state:SetAttribute("Radio", `{caller.name}: Thank you! {caller.story}`)
		end
	end)
	distress = { room = room, objective = objective }
	local x, y = Maze.coords(N, room)
	state:SetAttribute("Radio", `{caller.name}: {Distress.line(caller, Layout.Zones[Layout.zone(N, x, y)])}`)
end

local escapeAt -- when the ship leaves, during the final chase

-- The last beacon is lit: the ship starts up, the noise wakes Stillers, and everyone runs.
local function startEscape(now)
	nextCall = nil -- no new distress calls now
	local toShip = Maze.distances(maze, N * N)
	local furthest = 0
	for player in data do
		local r = root(player)
		if r and status(player) ~= "lobby" then furthest = math.max(furthest, toShip[cellAt(r.Position)]) end
	end
	escapeAt = now + Stages.escapeSeconds(furthest, Config.Escape.Seconds, Config.Escape.PerRoom)
	state:SetAttribute("Notice", if mode.Chase == 0 then "The Lantern Moth is warming up. Head for the ship when you like."
		else "The ground is shaking. Get to the Lantern Moth!")

	-- Wake the closest sleepers, but never one right beside somebody.
	local sleepers = {}
	for _, stiller in stillers do
		if stiller.awake then continue end
		local steps = Maze.distances(maze, cellAt(stiller.model.PrimaryPart.Position))
		local nearest, best = nil, math.huge
		for player in data do
			if canBeHunted(player) and steps[cellAt(root(player).Position)] < best then
				nearest, best = player, steps[cellAt(root(player).Position)]
			end
		end
		if nearest and best >= 3 and best <= Config.GiveUpSteps then
			table.insert(sleepers, { stiller = stiller, player = nearest, steps = best })
		end
	end
	table.sort(sleepers, function(a, b) return a.steps < b.steps end)
	for i = 1, math.min(mode.Chase, #sleepers) do
		setAwake(sleepers[i].stiller, true, sleepers[i].player)
	end
end

local function finish(won, reason)
	endDistress()
	escapeAt = nil
	state:SetAttribute("Escape", 0)
	local nextIndex, escapedPlanet = Stages.after(stageIndex, won)
	local result = if not won then (reason or "The Stillers got everyone.") .. " Try that stage again."
		elseif escapedPlanet then "You made it off the planet!"
		else `Stage complete! Next: {Stages.List[nextIndex].name}`
	stageIndex = nextIndex
	showStage()
	state:SetAttribute("Result", result)
	state:SetAttribute("Phase", "waiting")
	for _, player in Players:GetPlayers() do
		if status(player) ~= "lobby" then sendToLobby(player) end
	end
end

-- The most popular vote wins. A tie goes to the gentler version.
local function chooseMode(crew)
	local votes = {}
	for _, player in (crew or Players:GetPlayers()) do
		local vote = player:GetAttribute("Vote")
		if vote then votes[vote] = (votes[vote] or 0) + 1 end
	end
	local winner, most = Config.DefaultMode, 0
	for _, name in Config.ModeOrder do
		if (votes[name] or 0) > most then winner, most = name, votes[name] end
	end
	return winner
end

-- Show one explorer's dots to the rest of the team.
local SHARED = { wall = true, floor = true, ceiling = true, wall1 = true, wall2 = true, wall3 = true,
	wall4 = true, hedge = true, crate = true, sludge = true, board = true, power = true, exit = true, hide = true,
	chime = true, vault = true, relic = true, crack = true, art = true, claw = true }
dotsRemote.OnServerEvent:Connect(function(player, batch)
	local d = data[player]
	local r = root(player)
	if not d or not r or status(player) ~= "free" or type(batch) ~= "table" or #batch > 40 then return end
	local now = os.clock()
	if now < (d.nextDots or 0) then return end
	d.nextDots = now + 0.2
	d.heardUntil = now + 0.3 -- dots mean scanning, whatever the player's own game says

	local clean = {}
	for i = 1, math.min(#batch, 40) do
		local dot = batch[i]
		if type(dot) == "table" and typeof(dot[1]) == "Vector3" and SHARED[dot[2]]
			and (dot[1] - r.Position).Magnitude <= scanRange(player) + 10 then
			table.insert(clean, { dot[1], dot[2] })
		end
	end
	for _, other in Players:GetPlayers() do
		if other ~= player and status(other) ~= "lobby" then
			dotsRemote:FireClient(other, clean)
		end
	end
end)

runRemote.OnServerEvent:Connect(function(player, wants)
	if data[player] then data[player].wantsRun = wants == true end
end)

voteRemote.OnServerEvent:Connect(function(player, name)
	if type(name) ~= "string" or not table.find(Config.ModeOrder, name) then return end
	player:SetAttribute("Vote", name)
	state:SetAttribute("NextMode", chooseMode())
end)

local function startRound(crew)
	local name = chooseMode(crew)
	mode = Config.Modes[name]
	state:SetAttribute("Mode", name)
	state:SetAttribute("NextMode", name)
	endDistress()
	buildMap()
	frozen = Frozen.new()
	placeMagic()
	state:SetAttribute("Radio", "")
	state:SetAttribute("Notice", "")
	if Distress.allowed(Stages.List[stageIndex].kind) then
		nextCall = os.clock() + math.random(Config.Distress.After[1], Config.Distress.After[2])
	end
	state:SetAttribute("Cells", 0)
	state:SetAttribute("Result", "")
	for _, player in crew do
		local d = data[player]
		if d and root(player) then
			d.struggled = false
			d.warded = false
			d.bag = Bag.new()
			showBag(player, d.bag)
			d.stamina = Stamina.new()
			player:SetAttribute("Stamina", 1)
			player:SetAttribute("Running", false)
			d.noise = Noise.new()
			player:SetAttribute("Noise", 0)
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

-- A Stiller standing in flare light cannot move.
function lit(stiller) -- declared above
	local folder = workspace:FindFirstChild("Flares")
	for _, flare in (if folder then folder:GetChildren() else {}) do
		local radius = flare:GetAttribute("Radius")
		if radius and (flare.Position - stiller.model.PrimaryPart.Position).Magnitude < radius then
			return true
		end
	end
	return false
end

RunService.Heartbeat:Connect(function(dt)
	if state:GetAttribute("Phase") ~= "playing" then return end
	local now = os.clock()
	local free, grabbed, escaped, canStruggle = 0, 0, false, false
	if nextCall and now >= nextCall then startDistress(now) end
	checkCracks(dt)

	for player, d in data do
		local r = root(player)
		if status(player) ~= "lobby" then listen(player, d, now, dt) end
		if status(player) == "free" and r then
			free += 1
			checkFloor(player, r.Position, now, dt)
			if distress then
				player:SetAttribute("Signal", Distress.signal(Maze.distances(maze, distress.room)[cellAt(r.Position)]))
			end
			for i = #pickups, 1, -1 do
				local objective = pickups[i]
				if objective.kind == "cells" and (objective.main.Position - r.Position).Magnitude < 5 then
					done(objective)
					objective.model:Destroy()
				end
			end
			if #pickups == 0 and (exitPosition - r.Position).Magnitude < 6 then escaped = true end
			-- Once everything is done the gate lights up, so it can be seen in the dark.
			if #pickups == 0 and exitDoor.Material ~= Enum.Material.Neon then
				exitDoor.Material, exitDoor.Color = Enum.Material.Neon, Color3.fromRGB(70, 255, 140)
				local glow = Instance.new("PointLight")
				glow.Color, glow.Range, glow.Brightness = exitDoor.Color, 30, 3
				glow.Parent = exitDoor
			end
			-- Where the arrow on this player's screen points: the nearest thing left, or the gate.
			local goal, name, nearest = exitPosition, "gate", math.huge
			for _, objective in pickups do
				local distance = (objective.main.Position - r.Position).Magnitude
				if distance < nearest then
					goal, name, nearest = objective.main.Position, GOAL_NAMES[objective.kind], distance
				end
			end
			player:SetAttribute("GoalAt", goal)
			player:SetAttribute("GoalName", name)
			if mode.Blink and now >= d.nextBlink then
				d.nextBlink = now + math.random(mode.Blink[1], mode.Blink[2])
				player:SetAttribute("Blinking", true)
				task.delay(Config.BlinkLength, function()
					if player.Parent then player:SetAttribute("Blinking", false) end
				end)
			end
		elseif status(player) == "hidden" then
			local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if not r or not humanoid or humanoid.Health <= 0 then
				leaveHiding(player)
				player:SetAttribute("Status", "free")
				continue
			end
			free += 1 -- still in the round
			Stamina.step(d.stamina, false, false, dt)
			local left = Hiding.secondsLeft(d.hidingPlace.use, now)
			player:SetAttribute("HideLeft", left)
			if left == 0 then leaveHiding(player, true) end
		elseif status(player) == "grabbed" then
			grabbed += 1
			if player:GetAttribute("CanStruggle") or canEscape(d) then canStruggle = true end
			if now > d.grabbedUntil then sendToLobby(player) end
		end
	end

	for _, place in hidingPlaces do
		if not place.model:GetAttribute("Open") and Hiding.ready(place.use, now) then
			place.model:SetAttribute("Open", true)
		end
	end

	-- The team only wins once nobody is left held.
	if escaped and grabbed == 0 then
		finish(true)
		return
	end
	if free == 0 and not canStruggle then
		finish(false)
		return
	end
	if not escapeAt and #pickups == 0 and Stages.List[stageIndex].kind == "beacons" then startEscape(now) end
	if escapeAt then
		local left = math.ceil(escapeAt - now)
		if left <= 0 and mode.Chase > 0 then
			finish(false, "The Lantern Moth had to leave without you.")
			return
		end
		state:SetAttribute("Escape", if left > 0 then left else -1)
	end

	for _, stiller in stillers do
		if stiller.awake and now > stiller.wakeAt and not Frozen.isFrozen(frozen, stiller, now) then
			if watched(stiller) or lit(stiller) then
				stiller.steps.Playing = false
			else
				moveStiller(stiller, dt)
			end
		end
	end
end)

-- Boarding: the first one aboard is captain, picks the seats and can launch.
local boarded = {} -- players on the deck, in the order they arrived
local captain, chosenSize
local ready, waited, countdown = false, 0, 0

local function onDeck(player)
	local r = root(player)
	if not r or not data[player] or player:GetAttribute("Status") ~= "lobby" then return false end
	local offset = r.Position - DECK
	return math.abs(offset.X) < 9 and math.abs(offset.Z) < 7 and offset.Y > 0 and offset.Y < 8
end

crewRemote.OnServerEvent:Connect(function(player, choice)
	if player ~= captain then return end
	if choice == "ready" then
		ready = true
	elseif type(choice) == "number" and choice % 1 == 0 and choice >= 1 and choice <= Config.MaxCrew then
		chosenSize = choice
	end
end)

while true do
	task.wait(0.25)
	if state:GetAttribute("Phase") ~= "waiting" then continue end

	for i = #boarded, 1, -1 do
		if not boarded[i].Parent or not onDeck(boarded[i]) then table.remove(boarded, i) end
	end
	for _, player in Players:GetPlayers() do
		if onDeck(player) and not table.find(boarded, player) then table.insert(boarded, player) end
	end
	-- A new captain starts the wait again.
	if boarded[1] ~= captain then
		captain = boarded[1]
		chosenSize, ready, waited, countdown = nil, false, 0, 0
	end

	local size = Stages.crewSize(chosenSize, Config.MaxCrew)
	for _, player in Players:GetPlayers() do
		local seat = table.find(boarded, player)
		player:SetAttribute("Aboard", seat ~= nil and seat <= size)
		if not player:GetAttribute("Aboard") then player:SetAttribute("CrewRole", "") end
	end
	-- Hand out roles in boarding order, up to the limit for the version this crew voted for.
	local seated, picks = {}, {}
	for i = 1, math.min(size, #boarded) do
		seated[i], picks[i] = boarded[i], boarded[i]:GetAttribute("Role") or ""
	end
	for i, key in Roles.assign(picks, Roles.limit(chooseMode(seated))) do
		seated[i]:SetAttribute("CrewRole", key)
	end
	if captain then
		waited += 0.25
		if countdown > 0 or Stages.startCountdown(ready, waited, Config.CrewWait) then
			countdown += 0.25
		end
	end
	state:SetAttribute("CrewSize", size)
	state:SetAttribute("Aboard", math.min(#boarded, size))
	state:SetAttribute("Captain", if captain then captain.Name else "")
	state:SetAttribute("Waiting", if captain then math.max(0, math.ceil(Config.CrewWait - waited)) else 0)
	state:SetAttribute("Launch", if countdown > 0 then math.ceil(Config.LaunchCountdown - countdown) else 0)

	if captain and countdown >= Config.LaunchCountdown then
		local crew = {}
		for i = 1, math.min(size, #boarded) do table.insert(crew, boarded[i]) end
		table.clear(boarded)
		captain, chosenSize, ready, waited, countdown = nil, nil, false, 0, 0
		for _, player in Players:GetPlayers() do player:SetAttribute("Aboard", false) end
		startRound(crew)
	end
end

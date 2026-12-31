-- Builds the coast and runs the races. Each car is driven on its owner's device;
-- the server keeps the clock, the checkpoints and the places.
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage.Shared
local Checkpoints = require(Shared.Checkpoints)
local Conditions = require(Shared.Conditions)
local Course = require(Shared.Course)
local Drive = require(Shared.Drive)
local Format = require(Shared.Format)
local Routes = require(Shared.Routes)
local Skyline = require(Shared.Skyline)
local Tour = require(Shared.Tour)
local Standings = require(Shared.Standings)
local Track = require(Shared.Track)

Players.CharacterAutoLoads = false
Lighting.ClockTime = 16.2
Lighting.Brightness = 2.5
Lighting.OutdoorAmbient = Color3.fromRGB(140, 140, 160)
Lighting.FogEnd, Lighting.FogStart = 1800, 700 -- hides the other stretches
Lighting.FogColor = Color3.fromRGB(185, 210, 230)

-- A warm late-afternoon look: glow on bright things, richer colour, sun rays and clouds.
local function effect(class, settings, parent)
	local e = Instance.new(class)
	for key, value in settings do e[key] = value end
	e.Parent = parent or Lighting
end
effect("BloomEffect", { Intensity = 0.6, Size = 24, Threshold = 0.95 })
effect("ColorCorrectionEffect", { Saturation = 0.18, Contrast = 0.08, TintColor = Color3.fromRGB(255, 246, 232) })
effect("SunRaysEffect", { Intensity = 0.08, Spread = 0.8 })
effect("Clouds", { Cover = 0.55, Density = 0.45, Color = Color3.fromRGB(255, 240, 225) }, workspace.Terrain)

local rgb = Color3.fromRGB

local state = Instance.new("Folder")
state.Name = "Race"
state:SetAttribute("Phase", "lobby") -- lobby, countdown, grid, racing, results
state:SetAttribute("Count", 0)
state:SetAttribute("Board", "")
state:SetAttribute("Sky", "day")
state:SetAttribute("Weather", "clear")
state:SetAttribute("Course", "beach")
state.Parent = ReplicatedStorage

local function remote(name, class)
	local r = Instance.new(class or "RemoteEvent")
	r.Name = name
	r.Parent = ReplicatedStorage
	return r
end
local joinRemote = remote("Join")
local checkpointRemote = remote("Checkpoint")
local poseRemote = remote("Pose", "UnreliableRemoteEvent")

---------------------------------------------------------------- the world

local world = Instance.new("Folder")
world.Name = "Coast"

local function part(size, cframe, colour, material, shape)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide = true, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Size, p.CFrame, p.Color = size, cframe, colour
	p.Material = material or Enum.Material.SmoothPlastic
	p.Parent = world
	return p
end

local function ball(d, at, colour, material)
	part(Vector3.new(d, d, d), CFrame.new(at), colour, material, Enum.PartType.Ball)
end

local upright = CFrame.Angles(0, 0, math.rad(90))
local function tube(height, d, at, colour, material)
	part(Vector3.new(height, d, d), CFrame.new(at + Vector3.new(0, height / 2, 0)) * upright, colour, material,
		Enum.PartType.Cylinder)
end

-- Giant things for each row of the pyramid: beach, boardwalk, rock pool, garden.
local THEMES = {
	{
		ground = rgb(226, 204, 150), material = Enum.Material.Sand,
		road = { rgb(215, 75, 65), rgb(245, 235, 215), rgb(45, 120, 160), rgb(245, 235, 215) },
		roadMaterial = Enum.Material.Fabric,
		prop = function(at, rng)
			if rng:NextNumber() < 0.5 then
				local d = rng:NextNumber(16, 30)
				ball(d, at + Vector3.new(0, d / 2, 0), rgb(215, 75, 65))
			else -- bucket
				tube(24, 20, at, rgb(45, 120, 160))
				tube(2, 23, at + Vector3.new(0, 23, 0), rgb(245, 200, 70))
			end
		end,
	},
	{
		ground = rgb(214, 190, 140), material = Enum.Material.Sand,
		road = { rgb(168, 122, 78), rgb(150, 108, 68) }, roadMaterial = Enum.Material.WoodPlanks,
		prop = function(at, rng)
			if rng:NextNumber() < 0.5 then -- ice lolly, stuck in the sand
				local lean = CFrame.new(at) * CFrame.Angles(0, rng:NextNumber(0, 6.3), rng:NextNumber(-0.3, 0.3))
				part(Vector3.new(3, 14, 1.5), lean * CFrame.new(0, 7, 0), rgb(200, 165, 115), Enum.Material.Wood)
				part(Vector3.new(12, 22, 5), lean * CFrame.new(0, 24, 0), rgb(240, 130, 160))
			else -- bottle cap
				tube(4, rng:NextNumber(18, 26), at, rgb(200, 205, 215), Enum.Material.Metal)
			end
		end,
	},
	{
		ground = rgb(120, 140, 150), material = Enum.Material.Slate,
		road = { rgb(96, 100, 112) }, roadMaterial = Enum.Material.Asphalt,
		prop = function(at, rng)
			if rng:NextNumber() < 0.7 then
				local d = rng:NextNumber(14, 34)
				ball(d, at + Vector3.new(0, d / 4, 0), rgb(105, 110, 120), Enum.Material.Slate)
			else -- shell
				ball(16, at + Vector3.new(0, 5, 0), rgb(245, 205, 190))
			end
		end,
	},
	{
		ground = rgb(98, 160, 88), material = Enum.Material.Grass,
		road = { rgb(190, 180, 165), rgb(172, 160, 146) }, roadMaterial = Enum.Material.Cobblestone,
		prop = function(at, rng)
			if rng:NextNumber() < 0.5 then -- flower pot
				tube(18, 16, at, rgb(196, 110, 70))
				for _ = 1, 3 do
					ball(9, at + Vector3.new(rng:NextNumber(-6, 6), 22, rng:NextNumber(-6, 6)), rgb(240, 120, 170))
				end
			else -- daisy
				tube(20, 2, at, rgb(70, 130, 60))
				ball(12, at + Vector3.new(0, 22, 0), rgb(250, 250, 240))
				ball(5, at + Vector3.new(0, 27, 0), rgb(245, 200, 60))
			end
		end,
	},
	{ -- 5: the Arctic
		ground = rgb(238, 244, 252), material = Enum.Material.Snow,
		road = { rgb(178, 210, 232), rgb(196, 222, 240) }, roadMaterial = Enum.Material.Ice,
		prop = function(at, rng)
			local choice = rng:NextNumber()
			if choice < 0.45 then -- snowy pine
				tube(8, 4, at, rgb(110, 80, 55), Enum.Material.Wood)
				for i = 0, 3 do
					tube(5, 22 - i * 5, at + Vector3.new(0, 7 + i * 5, 0), rgb(50, 100, 80))
					tube(0.8, 18 - i * 5, at + Vector3.new(0, 12 + i * 5, 0), rgb(245, 250, 255))
				end
			elseif choice < 0.75 then -- iceberg
				for i = 0, 2 do
					local w = rng:NextNumber(14, 24) - i * 5
					part(Vector3.new(w, 12, w), CFrame.new(at + Vector3.new(i * 2, 5 + i * 10, 0))
						* CFrame.Angles(0, rng:NextNumber(0, 6.3), rng:NextNumber(-0.2, 0.2)), rgb(190, 228, 245),
						Enum.Material.Ice)
				end
			elseif choice < 0.9 then -- igloo
				ball(18, at + Vector3.new(0, 1, 0), rgb(232, 240, 250), Enum.Material.Snow)
				part(Vector3.new(6, 5, 6), CFrame.new(at + Vector3.new(0, 2.5, 9)), rgb(232, 240, 250), Enum.Material.Snow)
				part(Vector3.new(3.5, 3.5, 0.5), CFrame.new(at + Vector3.new(0, 1.8, 12)), rgb(70, 90, 120))
			else -- a polar bear, minding its own business
				local fur = rgb(250, 248, 238)
				part(Vector3.new(6, 6, 11), CFrame.new(at + Vector3.new(0, 6, 0)), fur)
				ball(5.5, at + Vector3.new(0, 9, -6.5), fur)
				ball(1.4, at + Vector3.new(0, 8.6, -9.2), rgb(40, 40, 45))
				for x = -1, 1, 2 do
					ball(1.6, at + Vector3.new(x * 2, 11.8, -6), fur)
					for z = -1, 1, 2 do
						part(Vector3.new(2, 4, 2.4), CFrame.new(at + Vector3.new(x * 2, 2, z * 3.8)), fur)
					end
				end
			end
		end,
	},
}

local ROW = { 1, 2, 2, 3, 3, 3, 4, 4, 4, 4, [11] = 5, [12] = 5, [13] = 5 } -- which row each stretch is in

-- Where each city stands: beside which stretches, and on which side of the road (1 is right).
local New_York, San_Francisco = require(Shared.CityNewYork), require(Shared.CitySanFrancisco)
local CITIES = {
	[1] = { city = New_York, side = 1 },
	[7] = { city = San_Francisco, side = -1 }, [8] = { city = San_Francisco, side = -1 },
	[9] = { city = San_Francisco, side = -1 }, [10] = { city = San_Francisco, side = -1 },
}

-- Puts the city just clear of the furthest the road swings toward it. Returns the
-- ground it covers, so the giant props keep off it.
local function cityBeside(course, spot)
	local x, z = Course.sample(course, course.startAt + 650)
	local reach = x * spot.side
	for _, point in course.points do
		if math.abs(point.z - z) < 720 then reach = math.max(reach, point.x * spot.side) end
	end
	local front = (reach + 130) * spot.side
	local base = CFrame.fromMatrix(Vector3.new(front, 0, z), Vector3.new(0, 0, spot.side), Vector3.yAxis)
	Skyline.build(spot.city, base, world)
	local far = front + 360 * spot.side
	return { minX = math.min(front, far) - 100, maxX = math.max(front, far) + 100, minZ = z - 720, maxZ = z + 720 }
end

local function facing(course, s)
	local x, z, heading = Course.sample(course, s)
	return CFrame.new(x, 0, z) * CFrame.Angles(0, heading, 0)
end

local function line(course, s, a, b)
	local across = facing(course, s)
	for i = -8, 7 do
		for row = 0, 1 do
			part(Vector3.new(2.1, 0.05, 2), across * CFrame.new(i * 2.1 + 1, 0.35, row * 2 - 1),
				if (i + row) % 2 == 0 then a else b)
		end
	end
end

local function sign(at, text, colour)
	part(Vector3.new(1.2, 12, 1.2), at * CFrame.new(0, 6, 0), rgb(120, 90, 60), Enum.Material.Wood)
	local board = part(Vector3.new(16, 7, 0.6), at * CFrame.new(0, 14, 0), colour)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back -- toward the cars coming up the road
	gui.Parent = board
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3, label.TextScaled, label.Font = rgb(255, 255, 255), true, Enum.Font.GothamBlack
	label.Text = text
	label.Parent = gui
end

for n = 1, 13 do
	local course = Course.get(n)
	local theme = THEMES[ROW[n]]
	local points = course.points
	local low, high = Vector3.new(math.huge, 0, math.huge), Vector3.new(-math.huge, 0, -math.huge)
	for i = 1, #points do
		local at = Vector3.new(points[i].x, 0, points[i].z)
		low, high = low:Min(at), high:Max(at)
	end
	local size = high - low + Vector3.new(500, 0, 500)
	part(Vector3.new(size.X, 2, size.Z), CFrame.new((low + high) / 2 + Vector3.new(0, -1, 0)), theme.ground, theme.material)

	-- Road in pieces two points long, to keep the number of parts down.
	for i = 1, #points - 1, 2 do
		local a, b = points[i], points[math.min(i + 2, #points)]
		local from, to = Vector3.new(a.x, 0, a.z), Vector3.new(b.x, 0, b.z)
		local length = (to - from).Magnitude
		local face = CFrame.lookAt((from + to) / 2, to)
		local lift = 0.1 + (i % 3) * 0.004
		part(Vector3.new(Track.RoadHalf * 2, 0.2, length + 2), face + Vector3.new(0, lift, 0),
			theme.road[(i // 8) % #theme.road + 1], theme.roadMaterial)
		if i % 8 < 4 then
			part(Vector3.new(0.8, 0.05, length), face + Vector3.new(0, 0.3, 0), rgb(250, 240, 200))
		end
		if i % 4 == 1 then -- a red and white barrier right where the car stops
			local far = points[math.min(i + 4, #points)]
			local ahead = Vector3.new(far.x, 0, far.z)
			local rail = CFrame.lookAt((from + ahead) / 2, ahead)
			for side = -1, 1, 2 do
				local kerb = part(Vector3.new(0.9, 1.4, (ahead - from).Magnitude + 1),
					rail * CFrame.new(side * (Track.WallHalf + 2.6), 0.9, 0),
					if i % 8 == 1 then rgb(215, 60, 55) else rgb(245, 242, 232))
				kerb.CastShadow = false
			end
		end
		if i % 6 == 1 then -- edge pebbles flash past and show your speed
			for side = -1, 1, 2 do
				local at = face * CFrame.new(side * (Track.WallHalf + 4.5), 1.2, 0)
				ball(2.6, at.Position, if i % 12 == 1 then rgb(245, 245, 240) else rgb(225, 80, 70))
			end
		end
	end

	line(course, course.startAt, rgb(20, 20, 24), rgb(250, 250, 250))
	for k = 1, Course.PerStretch - 1 do
		local s = Course.checkpoint(course, k)
		line(course, s, rgb(245, 200, 60), rgb(250, 250, 250))
		for side = -1, 1, 2 do
			part(Vector3.new(1.5, 16, 1.5), facing(course, s) * CFrame.new(side * (Track.RoadHalf + 3), 8, 0),
				rgb(245, 200, 60), Enum.Material.Neon)
		end
	end
	line(course, course.endAt, rgb(90, 210, 120), rgb(250, 250, 250))
	local fork = facing(course, course.endAt)
	if n <= 10 then
		sign(fork * CFrame.new(-11, 0, 0), "← GENTLE", rgb(40, 130, 90))
		sign(fork * CFrame.new(11, 0, 0), "HARD →", rgb(190, 70, 60))
	elseif n < 13 then
		sign(fork * CFrame.new(Track.WallHalf + 12, 0, 0), if n == 11 then "SNOWMOBILES AHEAD" else "SNOW TRUCKS AHEAD",
			rgb(50, 90, 160))
	else -- the North Pole: a striped pole with a gold ball, just past the finish
		local at = (fork * CFrame.new(Track.WallHalf + 8, 0, -10)).Position
		for i = 0, 7 do
			tube(5, 5, at + Vector3.new(0, i * 5, 0), if i % 2 == 0 then rgb(210, 50, 55) else rgb(250, 250, 250))
		end
		ball(8, at + Vector3.new(0, 43, 0), rgb(245, 200, 60), Enum.Material.Neon)
		sign(fork * CFrame.new(-(Track.WallHalf + 12), 0, 0), "NORTH POLE", rgb(190, 60, 60))
	end
	if n > 10 then -- curtains of northern lights, shown after dark
		for i = 1, 14 do
			local s = course.startAt + (course.endAt - course.startAt) * i / 14
			local curtainAt = facing(course, s) * CFrame.new(math.sin(i * 1.3) * 130, 150 + math.sin(i * 0.9) * 25, -200)
			local curtain = part(Vector3.new(190, 70, 1), curtainAt, if i % 3 == 0 then rgb(170, 90, 230) else rgb(80, 240, 170),
				Enum.Material.Neon)
			curtain.Transparency, curtain.CastShadow = 1, false
			CollectionService:AddTag(curtain, "Aurora")
		end
	end

	local taken = if CITIES[n] then cityBeside(course, CITIES[n]) else nil

	local rng = Random.new(n * 11)
	local placed, tries = 0, 0
	while placed < 30 and tries < 600 do
		tries += 1
		local at = Vector3.new(rng:NextNumber(low.X - 200, high.X + 200), 0, rng:NextNumber(low.Z - 200, high.Z + 200))
		if Track.nearest(points, at.X, at.Z, true) < Track.WallHalf + 22 then continue end
		if taken and at.X > taken.minX and at.X < taken.maxX and at.Z > taken.minZ and at.Z < taken.maxZ then continue end
		placed += 1
		theme.prop(at, rng)
	end
end
world.Parent = workspace

---------------------------------------------------------------- the races

local JOIN_SECONDS, GRID_SECONDS, RESULT_SECONDS = 8, 3, 15
local MAX_RACERS = 8
local waiting = {} -- players who have asked to race, in order
local racers = {} -- [player] = their run
local phaseEnds = 0

local changeAt = os.clock() + 40 -- in the lobby the sky moves on by itself
local function newSky()
	local sky, weather = Conditions.pick(function(n) return math.random(n) end)
	if state:GetAttribute("Course") == "arctic" and state:GetAttribute("Phase") ~= "lobby" then
		weather = if math.random() < 0.6 then "snow" else "clear" -- no rain up there
	end
	state:SetAttribute("Sky", sky)
	state:SetAttribute("Weather", weather)
	changeAt = os.clock() + 40
end

local function setPhase(phase, seconds)
	state:SetAttribute("Phase", phase)
	phaseEnds = os.clock() + (seconds or 0)
end

joinRemote.OnServerEvent:Connect(function(player, wanted)
	local phase = state:GetAttribute("Phase")
	if (phase ~= "lobby" and phase ~= "countdown") or table.find(waiting, player) or #waiting >= MAX_RACERS then return end
	table.insert(waiting, player)
	player:SetAttribute("Joined", true)
	if phase == "lobby" then -- the first to press picks the race
		state:SetAttribute("Course", Tour.kind(wanted))
		setPhase("countdown", JOIN_SECONDS)
	end
end)

-- The shortest a third of a stretch could honestly take.
local function quickest(course)
	return (course.endAt - course.startAt) / Course.PerStretch / (Drive.Feel.BoostSpeed * 1.5)
end

checkpointRemote.OnServerEvent:Connect(function(player, number, side)
	local run = racers[player]
	if not run or state:GetAttribute("Phase") ~= "racing" or type(number) ~= "number" then return end
	if number ~= run.clock.passed + 1 then return end
	local kind = state:GetAttribute("Course")
	if os.clock() - run.last < quickest(Course.get(Tour.stretch(kind, run.route, run.clock.passed))) then return end
	local isFork = kind == "beach" and number % Course.PerStretch == 0
	if isFork and side ~= "left" and side ~= "right" then return end
	if not Checkpoints.reach(run.clock, number, Course.BonusSeconds) then return end
	run.last = os.clock()
	if isFork then Routes.choose(run.route, side) end
end)

poseRemote.OnServerEvent:Connect(function(player, stretch, x, z, heading)
	if type(stretch) ~= "number" or type(x) ~= "number" or type(z) ~= "number" or type(heading) ~= "number" then return end
	if stretch % 1 ~= 0 or stretch < 1 or stretch > 13 or x ~= x or z ~= z or heading ~= heading then return end
	local run = racers[player]
	if run then run.x, run.z = x, z end
	for _, other in Players:GetPlayers() do
		if other ~= player then poseRemote:FireClient(other, player, stretch, x, z, heading) end
	end
end)

local function leave(player)
	local i = table.find(waiting, player)
	if i then table.remove(waiting, i) end
	racers[player] = nil
end
Players.PlayerRemoving:Connect(leave)

local function standings()
	local list = {}
	for player, run in racers do
		local toNext = math.huge
		local kind = state:GetAttribute("Course")
		if run.x and not Tour.done(kind, run.route, run.clock.passed) then
			local course = Course.get(Tour.stretch(kind, run.route, run.clock.passed))
			local _, _, _, index, bx, bz = Track.nearest(course.points, run.x, run.z, true)
			local k = run.clock.passed % Course.PerStretch + 1
			toNext = Course.checkpoint(course, k) - Course.distance(course, index, bx, bz)
		end
		table.insert(list, { player = player, run = run, finished = run.clock.finished, time = run.clock.total,
			passed = run.clock.passed, toNext = toNext })
	end
	return Standings.order(list)
end

local function start()
	table.clear(racers)
	for slot, player in waiting do
		racers[player] = { clock = Checkpoints.new(Course.StartSeconds, Tour.total(state:GetAttribute("Course"))), route = Routes.new(), last = 0 }
		player:SetAttribute("Slot", slot)
		player:SetAttribute("Joined", false)
		player:SetAttribute("Left", Course.StartSeconds)
		player:SetAttribute("Passed", 0)
		player:SetAttribute("Place", "")
	end
	table.clear(waiting)
	setPhase("grid", GRID_SECONDS)
	newSky() -- each race has its own
end

local function ending(run)
	if state:GetAttribute("Course") == "arctic" then return "The North Pole" end
	return Routes.Endings[Routes.ending(run.route)].name
end

local function results()
	local lines = {}
	for place, entry in standings() do
		local detail = if entry.finished
			then `{Format.clock(entry.time)}   {ending(entry.run)}`
			else `out of time at checkpoint {entry.passed} of {Tour.total(state:GetAttribute("Course"))}`
		table.insert(lines, `{Standings.place(place)}  {entry.player.DisplayName}   {detail}`)
	end
	state:SetAttribute("Board", table.concat(lines, "\n"))
	setPhase("results", RESULT_SECONDS)
end

local nextPlaces = 0
RunService.Heartbeat:Connect(function(dt)
	local phase = state:GetAttribute("Phase")
	local left = math.max(0, phaseEnds - os.clock())
	state:SetAttribute("Count", math.ceil(left))
	if phase == "lobby" and os.clock() > changeAt then newSky() end
	if phase == "countdown" then
		if #waiting == 0 then
			setPhase("lobby")
		elseif left == 0 then
			start()
		end
	elseif phase == "grid" and left == 0 then
		for _, run in racers do run.last = os.clock() end
		setPhase("racing")
	elseif phase == "racing" then
		local going = false
		for player, run in racers do
			Checkpoints.tick(run.clock, dt)
			player:SetAttribute("Left", run.clock.left)
			player:SetAttribute("Passed", run.clock.passed)
			if not run.clock.over and not run.clock.finished then going = true end
		end
		if not next(racers) then
			setPhase("lobby")
		elseif not going then
			results()
		elseif os.clock() >= nextPlaces then
			nextPlaces = os.clock() + 0.25
			local order = standings()
			for place, entry in order do
				entry.player:SetAttribute("Place", `{Standings.place(place)} of {#order}`)
			end
		end
	elseif phase == "results" and left == 0 then
		for player in racers do player:SetAttribute("Slot", 0) end
		table.clear(racers)
		setPhase("lobby")
	end
end)

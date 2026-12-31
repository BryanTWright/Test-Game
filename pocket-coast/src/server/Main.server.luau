-- Builds the coast. Each player's car is driven on their own device for now (stage 1).
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Track = require(ReplicatedStorage.Shared.Track)

Players.CharacterAutoLoads = false
Lighting.ClockTime = 16.2
Lighting.Brightness = 2.5
Lighting.OutdoorAmbient = Color3.fromRGB(140, 140, 160)

local rgb = Color3.fromRGB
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

part(Vector3.new(1400, 2, 1400), CFrame.new(190, -1, -90), rgb(226, 204, 150), Enum.Material.Sand)
part(Vector3.new(500, 0.5, 1400), CFrame.new(-360, 0, -90), rgb(60, 160, 190), Enum.Material.Glass) -- the sea

local points = Track.points()
local TOWEL = { rgb(215, 75, 65), rgb(245, 235, 215), rgb(45, 120, 160), rgb(245, 235, 215) }
for i, a in points do
	local b = points[i % #points + 1]
	local from, to = Vector3.new(a.x, 0, a.z), Vector3.new(b.x, 0, b.z)
	local length = (to - from).Magnitude
	local face = CFrame.lookAt((from + to) / 2, to)
	local lift = 0.1 + (i % 3) * 0.004
	-- The first corner stretch is a giant striped beach towel.
	local towel = i < 30
	part(Vector3.new(Track.RoadHalf * 2, 0.2, length + 3), face + Vector3.new(0, lift, 0),
		if towel then TOWEL[i // 3 % 4 + 1] else rgb(92, 92, 104),
		if towel then Enum.Material.Fabric else Enum.Material.Asphalt)
	if i % 4 < 2 and not towel then
		part(Vector3.new(0.8, 0.05, length), face + Vector3.new(0, 0.25, 0), rgb(250, 240, 200))
	end
	-- Pebbles mark the edge you bounce off. They flash past, which shows your speed.
	if i % 2 == 0 then
		for side = -1, 1, 2 do
			local at = face * CFrame.new(side * (Track.WallHalf + 4.5), 1.2, 0)
			if Track.nearest(points, at.X, at.Z) > Track.WallHalf then
				part(Vector3.new(2.6, 2.6, 2.6), at, if i % 4 == 0 then rgb(245, 245, 240) else rgb(225, 80, 70),
					nil, Enum.PartType.Ball)
			end
		end
	end
end

local start = CFrame.lookAt(Vector3.new(points[1].x, 0, points[1].z), Vector3.new(points[2].x, 0, points[2].z))
for i = -8, 7 do
	for row = 0, 1 do
		part(Vector3.new(2.1, 0.05, 2), start * CFrame.new(i * 2.1 + 1, 0.3, row * 2 - 1),
			if (i + row) % 2 == 0 then rgb(20, 20, 24) else rgb(250, 250, 250))
	end
end

-- Giant things left on the beach, only where they are clear of the road.
local rng = Random.new(7)
local upright = CFrame.Angles(0, 0, math.rad(90))
local placed = 0
while placed < 45 do
	local at = Vector3.new(rng:NextNumber(-90, 520), 0, rng:NextNumber(-440, 280))
	if Track.nearest(points, at.X, at.Z) < Track.WallHalf + 22 then continue end
	placed += 1
	local kind, colour = placed % 4, TOWEL[1 + 2 * (placed % 2)]
	if kind == 0 then -- beach ball
		local d = rng:NextNumber(16, 30)
		part(Vector3.new(d, d, d), CFrame.new(at + Vector3.new(0, d / 2, 0)), colour, nil, Enum.PartType.Ball)
	elseif kind == 1 then -- bucket
		part(Vector3.new(24, 20, 20), CFrame.new(at + Vector3.new(0, 12, 0)) * upright, colour, nil, Enum.PartType.Cylinder)
		part(Vector3.new(2, 23, 23), CFrame.new(at + Vector3.new(0, 24, 0)) * upright, rgb(245, 200, 70), nil, Enum.PartType.Cylinder)
	elseif kind == 2 then -- sandcastle
		part(Vector3.new(26, 14, 26), CFrame.new(at + Vector3.new(0, 7, 0)), rgb(205, 180, 125), Enum.Material.Sand)
		for x = -1, 1, 2 do
			for z = -1, 1, 2 do
				part(Vector3.new(24, 8, 8), CFrame.new(at + Vector3.new(x * 11, 12, z * 11)) * upright,
					rgb(214, 190, 135), Enum.Material.Sand, Enum.PartType.Cylinder)
			end
		end
	else -- ice lolly, stuck in the sand
		local lean = CFrame.new(at) * CFrame.Angles(0, rng:NextNumber(0, 6.3), rng:NextNumber(-0.3, 0.3))
		part(Vector3.new(3, 14, 1.5), lean * CFrame.new(0, 7, 0), rgb(200, 165, 115), Enum.Material.Wood)
		part(Vector3.new(12, 22, 5), lean * CFrame.new(0, 24, 0), rgb(240, 130, 160))
	end
end

world.Parent = workspace

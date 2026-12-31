-- Extra scenery: arches, chains, roots and rubble. None of it gives off light. Nothing here blocks a
-- walkway: it is all overhead, flat against a corner, or cannot be touched.
local Scenery = {}

local IRON = Color3.fromRGB(46, 46, 48)
local STONE = Color3.fromRGB(92, 94, 90)
local ROOT = Color3.fromRGB(70, 62, 50)

local function add(makePart, folder, size, cframe, colour, kind)
	local p = makePart(folder, size, cframe.Position, kind)
	p.CFrame = cframe
	p.Color = colour
	p.Material = Enum.Material.Slate
	p.CanCollide = false
	return p
end

-- A round, upright disc or drum: height tall and across wide, centred on cframe.
local function drum(makePart, folder, height, across, cframe, colour, kind)
	local p = add(makePart, folder, Vector3.new(height, across, across),
		cframe * CFrame.Angles(0, 0, math.rad(90)), colour, kind)
	p.Shape = Enum.PartType.Cylinder -- a cylinder's length runs along X, so it is stood up
	return p
end

local function arch(folder, makePart, centre, height, alongX, kind)
	local turn = CFrame.Angles(0, if alongX then 0 else math.rad(90), 0)
	local base = CFrame.new(centre) * turn
	add(makePart, folder, Vector3.new(9, 0.9, 1.2), base * CFrame.new(0, height - 0.6, 0), STONE, kind)
	for _, side in { -1, 1 } do
		add(makePart, folder, Vector3.new(3.4, 0.8, 1.2),
			base * CFrame.new(side * 5.2, height - 1.8, 0) * CFrame.Angles(0, 0, math.rad(-35 * side)), STONE, kind)
	end
end

local function hanging(folder, makePart, centre, height, colour, kind, rng)
	for _ = 1, rng:NextInteger(3, 5) do
		local length = rng:NextNumber(1.5, 4)
		local at = centre + Vector3.new(rng:NextNumber(-6, 6), height - length / 2, rng:NextNumber(-6, 6))
		add(makePart, folder, Vector3.new(0.18, length, 0.18),
			CFrame.new(at) * CFrame.Angles(math.rad(rng:NextNumber(-12, 12)), 0, math.rad(rng:NextNumber(-12, 12))),
			colour, kind)
	end
end

local function rubble(folder, makePart, centre, rng)
	for _ = 1, 6 do
		local size = rng:NextNumber(0.25, 0.8)
		local at = centre + Vector3.new(rng:NextNumber(-6.5, 6.5), size / 3, rng:NextNumber(-6.5, 6.5))
		add(makePart, folder, Vector3.new(size, size * 0.7, size),
			CFrame.new(at) * CFrame.Angles(0, rng:NextNumber(0, 6.28), rng:NextNumber(-0.5, 0.5)), STONE, "floor")
	end
end

-- Old traces on the floor, lying flat. They only show where your scan finds them.
local CLAW = Color3.fromRGB(150, 140, 132)

-- Three slashes side by side.
local function clawMarks(folder, makePart, centre, rng)
	local at = centre + Vector3.new(rng:NextNumber(-4, 4), 0.05, rng:NextNumber(-4, 4))
	local turn = CFrame.new(at) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
	for i = -1, 1 do
		add(makePart, folder, Vector3.new(2.4 - math.abs(i) * 0.5, 0.08, 0.18),
			turn * CFrame.new(i * 0.15, 0, i * 0.5), CLAW, "claw")
	end
end

-- A broken stone bench in a corner. One leg is short and the seat tilts.
local function benches(folder, makePart, centre, rng)
	local sx = if rng:NextNumber() < 0.5 then -1 else 1
	local sz = if rng:NextNumber() < 0.5 then -1 else 1
	local base = CFrame.new(centre + Vector3.new(sx * 4, 0, sz * 4)) * CFrame.Angles(0, math.atan2(sx, sz), 0)
	add(makePart, folder, Vector3.new(2.8, 0.35, 1.1),
		base * CFrame.new(0, 0.75, 0) * CFrame.Angles(0, 0, math.rad(4)), STONE, "wall1")
	add(makePart, folder, Vector3.new(2.8, 1.1, 0.25),
		base * CFrame.new(0, 1.25, 0.5), STONE, "wall1")
	add(makePart, folder, Vector3.new(0.35, 0.75, 1), base * CFrame.new(-1.15, 0.375, 0), STONE, "wall1")
	add(makePart, folder, Vector3.new(0.35, 0.45, 1), base * CFrame.new(1.15, 0.225, 0), STONE, "wall1")
end

-- A cluster of mushrooms, stems and caps.
local MUSHROOM = Color3.fromRGB(120, 140, 80)
local function mushrooms(folder, makePart, centre, rng)
	local at = centre + Vector3.new(rng:NextNumber(-3.5, 3.5), 0, rng:NextNumber(-3.5, 3.5))
	for _ = 1, rng:NextInteger(3, 5) do
		local spot = at + Vector3.new(rng:NextNumber(-1, 1), 0, rng:NextNumber(-1, 1))
		local height = rng:NextNumber(0.5, 1)
		add(makePart, folder, Vector3.new(0.22, height, 0.22),
			CFrame.new(spot + Vector3.new(0, height / 2, 0)), ROOT, "hedge")
		drum(makePart, folder, 0.15, 0.7, CFrame.new(spot + Vector3.new(0, height + 0.075, 0)), MUSHROOM, "hedge")
	end
end

-- Half-sunk barrels in a corner, two or three of them.
local function barrels(folder, makePart, centre, rng)
	local sx = if rng:NextNumber() < 0.5 then -1 else 1
	local sz = if rng:NextNumber() < 0.5 then -1 else 1
	local base = CFrame.new(centre + Vector3.new(sx * 4, 0, sz * 4)) * CFrame.Angles(0, math.atan2(sx, sz), 0)
	for i = 1, rng:NextInteger(2, 3) do
		local spot = if i == 1 then Vector3.new(0, 0, 0)
			elseif i == 2 then Vector3.new(-1.4, 0, -0.7) else Vector3.new(1.4, 0, -0.7)
		drum(makePart, folder, 1.4, 1.2, base * CFrame.new(spot + Vector3.new(0, 0.25, 0)), ROOT, "crate")
		drum(makePart, folder, 0.12, 1.35, base * CFrame.new(spot + Vector3.new(0, 0.9, 0)), IRON, "crate")
	end
end

-- A flat gear on the floor: a disc with eight teeth around it.
local function gears(folder, makePart, centre, rng)
	local at = centre + Vector3.new(rng:NextNumber(-3.2, 3.2), 0, rng:NextNumber(-3.2, 3.2))
	local turn = CFrame.new(at) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
	drum(makePart, folder, 0.1, 2.4, turn * CFrame.new(0, 0.05, 0), IRON, "floor")
	for i = 0, 7 do
		local angle = math.rad(i * 45)
		add(makePart, folder, Vector3.new(0.45, 0.1, 0.4),
			turn * CFrame.new(math.cos(angle) * 1.35, 0.05, math.sin(angle) * 1.35)
				* CFrame.Angles(0, -angle, 0), IRON, "floor")
	end
end

-- A short trail, left and right.
local function footprints(folder, makePart, centre, rng)
	local at = centre + Vector3.new(rng:NextNumber(-3, 3), 0.05, rng:NextNumber(-3, 3))
	local turn = CFrame.new(at) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
	for i = 0, rng:NextInteger(3, 4) do
		add(makePart, folder, Vector3.new(0.7, 0.08, 0.38),
			turn * CFrame.new(i * 1.3 - 2.5, 0, if i % 2 == 0 then 0.35 else -0.35), CLAW, "claw")
	end
end

-- Called once for each room. zone is 1 to 4.
function Scenery.decorate(folder, makePart, centre, height, zone, _index, rng)
	if rng:NextNumber() < 0.25 then
		arch(folder, makePart, centre, height, rng:NextNumber() > 0.5, "wall" .. zone)
	end
	if zone == 2 and rng:NextNumber() < 0.5 then
		hanging(folder, makePart, centre, height, ROOT, "hedge", rng)
	elseif zone >= 3 and rng:NextNumber() < 0.3 then
		hanging(folder, makePart, centre, height, IRON, "wall" .. zone, rng)
	end
	if rng:NextNumber() < 0.3 then rubble(folder, makePart, centre, rng) end
	if zone == 1 and rng:NextNumber() < 1 / 6 then benches(folder, makePart, centre, rng) end
	if zone == 2 and rng:NextNumber() < 1 / 5 then mushrooms(folder, makePart, centre, rng) end
	if zone == 3 and rng:NextNumber() < 1 / 5 then barrels(folder, makePart, centre, rng) end
	if zone == 4 and rng:NextNumber() < 1 / 6 then gears(folder, makePart, centre, rng) end
	if rng:NextNumber() < 0.125 then
		local trace = if rng:NextNumber() < 0.5 then clawMarks else footprints
		trace(folder, makePart, centre, rng)
	end
end

return Scenery

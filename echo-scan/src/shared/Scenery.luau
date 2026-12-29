-- Extra atmosphere: lanterns, arches, chains and roots. Nothing here blocks a
-- walkway: it is all overhead, flat against a corner, or cannot be touched.
local Scenery = {}

local IRON = Color3.fromRGB(46, 46, 48)
local STONE = Color3.fromRGB(92, 94, 90)
local ROOT = Color3.fromRGB(70, 62, 50)
local AMBER = Color3.fromRGB(226, 190, 130)

local function add(makePart, folder, size, cframe, colour, kind)
	local p = makePart(folder, size, cframe.Position, kind)
	p.CFrame = cframe
	p.Color = colour
	p.Material = Enum.Material.Slate
	p.CanCollide = false
	return p
end

local function lantern(folder, makePart, centre, height)
	add(makePart, folder, Vector3.new(0.15, 2.5, 0.15), CFrame.new(centre + Vector3.new(0, height - 1.25, 0)), IRON, "wall")
	local glass = add(makePart, folder, Vector3.new(0.7, 1, 0.7), CFrame.new(centre + Vector3.new(0, height - 3, 0)), AMBER, "power")
	glass.Material = Enum.Material.Neon
	glass.Transparency = 0.35
	local light = Instance.new("PointLight")
	light.Color = AMBER
	light.Range = 13
	light.Brightness = 0.7
	light.Parent = glass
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

-- Called once for each room. zone is 1 to 4.
function Scenery.decorate(folder, makePart, centre, height, zone, index, rng)
	if index % 7 == 1 then lantern(folder, makePart, centre, height) end
	if rng:NextNumber() < 0.25 then
		arch(folder, makePart, centre, height, rng:NextNumber() > 0.5, "wall" .. zone)
	end
	if zone == 2 and rng:NextNumber() < 0.5 then
		hanging(folder, makePart, centre, height, ROOT, "hedge", rng)
	elseif zone >= 3 and rng:NextNumber() < 0.3 then
		hanging(folder, makePart, centre, height, IRON, "wall" .. zone, rng)
	end
	if rng:NextNumber() < 0.3 then rubble(folder, makePart, centre, rng) end
end

return Scenery

-- Turns a city's layout (CityNewYork and friends) into parts beside a road.
local CollectionService = game:GetService("CollectionService")

local Skyline = {}

local rgb = Color3.fromRGB
local upright = CFrame.Angles(0, 0, math.rad(90))

-- How much the hills raise the ground at a spot.
local function lift(city, x, z)
	local y = 0
	for _, hill in city.hills or {} do
		for layer = 1, 5 do
			local r = hill.radius * (1 - (layer - 1) / 5)
			if (x - hill.x) ^ 2 + (z - hill.z) ^ 2 < r * r then y = math.max(y, hill.height * layer / 5) end
		end
	end
	return y
end

-- base is the middle of the city's front edge. Its x runs to the right as you look at
-- it, and its local -Z goes away from you.
function Skyline.build(city, base, parent)
	local model = Instance.new("Model")
	model.Name = city.name

	local function part(size, x, y, z, colour, material, shape, turn)
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		if shape then p.Shape = shape end
		p.Size, p.Color = size, colour
		p.Material = material or Enum.Material.SmoothPlastic
		p.CFrame = base * CFrame.new(x, y, -z) * (turn or CFrame.identity)
		p.Parent = model
		return p
	end

	-- Water in front, land behind. With a bridge, the water carries on underneath it.
	local shore = -600
	if city.bridge then
		for _, b in city.buildings do
			if b.name == city.bridge.to then shore = b.x + 90 end
		end
	end
	part(Vector3.new(1400, 0.6, 110), 0, 0.1, -30, rgb(60, 140, 180), Enum.Material.Glass)
	part(Vector3.new(shore + 700, 0.6, 320), (shore - 700) / 2, 0.1, 185, rgb(60, 140, 180), Enum.Material.Glass)
	part(Vector3.new(700 - shore, 1.4, 320), (shore + 700) / 2, 0.2, 185, rgb(150, 150, 140), Enum.Material.Concrete)

	for _, hill in city.hills or {} do
		for layer = 1, 5 do
			local d = 2 * hill.radius * (1 - (layer - 1) / 5)
			local h = hill.height / 5
			part(Vector3.new(h, d, d), hill.x, h * (layer - 0.5), hill.z, rgb(120, 162, 100),
				Enum.Material.Grass, Enum.PartType.Cylinder, upright)
		end
	end

	for _, b in city.buildings do
		local y = 0.8 + lift(city, b.x, b.z)
		for _, t in b.tiers do
			local colour = rgb(t.rgb[1], t.rgb[2], t.rgb[3])
			if t.shape == "cylinder" then
				part(Vector3.new(t.h, t.w, t.w), b.x, y + t.h / 2, b.z, colour, nil, Enum.PartType.Cylinder, upright)
			elseif t.shape == "ball" then
				local d = math.min(t.w, t.h, t.d)
				part(Vector3.new(d, d, d), b.x, y + t.h / 2, b.z, colour, nil, Enum.PartType.Ball)
			elseif t.shape == "pyramid" then
				local steps = if t.h > 40 then 12 else 3
				for i = 1, steps do
					local k = 1 - (i - 1) / steps
					part(Vector3.new(t.w * k, t.h / steps, t.d * k), b.x, y + t.h * (i - 0.5) / steps, b.z, colour)
				end
			else
				part(Vector3.new(t.w, t.h, t.d), b.x, y + t.h / 2, b.z, colour,
					if t.shape == "spire" then Enum.Material.Metal else nil)
				-- Rows of windows on the face you see; they light up after dark.
				if t.shape == "block" and t.h >= 24 and t.w >= 16 then
					for up = 8, t.h - 6, 14 do
						local window = part(Vector3.new(t.w - 6, 4, 0.4), b.x, y + up, b.z - t.d / 2 - 0.2,
							rgb(70, 92, 115), Enum.Material.Glass)
						CollectionService:AddTag(window, "Window")
					end
				end
			end
			y += t.h
		end
	end

	local bridge = city.bridge
	if bridge then
		local ends = {}
		for _, b in city.buildings do
			if b.name == bridge.from or b.name == bridge.to then
				local top = 0
				for _, t in b.tiers do top += t.h end
				table.insert(ends, { x = b.x, z = b.z, top = top })
			end
		end
		table.sort(ends, function(a, b) return a.x < b.x end)
		local left, right, z = ends[1], ends[2], ends[1].z
		local red = rgb(196, 74, 52)
		part(Vector3.new(right.x - left.x + bridge.past * 2, 4, 16), (left.x + right.x) / 2, bridge.deck, z, red)
		-- A cable is a chain of thin beams along a curve.
		local function cable(x1, y1, x2, y2, sag)
			local last
			for i = 0, 10 do
				local k = i / 10
				local point = base * Vector3.new(x1 + (x2 - x1) * k, y1 + (y2 - y1) * k - sag * 4 * k * (1 - k), -z)
				if last then
					local beam = part(Vector3.new(1.4, 1.4, (point - last).Magnitude), 0, 0, 0, red)
					beam.CFrame = CFrame.lookAt((point + last) / 2, point)
				end
				last = point
			end
		end
		cable(left.x - bridge.past, bridge.deck, left.x, left.top, 10)
		cable(left.x, left.top, right.x, right.top, left.top - bridge.deck - 10)
		cable(right.x, right.top, right.x + bridge.past, bridge.deck, 10)
	end

	model.Parent = parent
	return model
end

return Skyline

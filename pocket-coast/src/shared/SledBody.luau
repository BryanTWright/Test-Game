-- The Arctic vehicles that are not cars: a dog sled and a snowmobile. Forward is -Z.
-- Both work the same way as CarBody.
local SledBody = {}
local rgb = Color3.fromRGB

local WOOD, DARK, FUR = rgb(150, 100, 60), rgb(40, 40, 48), rgb(235, 235, 240)

local function maker(model, pieces)
	return function(size, x, y, z, colour, material, shape, kind)
		local p = Instance.new(kind or "Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		if shape then p.Shape = shape end
		p.Size, p.Color = size, colour
		p.Material = material or Enum.Material.SmoothPlastic
		p.Parent = model
		local piece = { part = p, offset = CFrame.new(x, y, z), dog = nil }
		table.insert(pieces, piece)
		return piece
	end
end

local function sled(piece, colour)
	for side = -1, 1, 2 do
		piece(Vector3.new(0.3, 0.3, 7.5), side * 1.4, 0.2, 1, WOOD, Enum.Material.Wood) -- runners
		piece(Vector3.new(0.25, 1.4, 0.25), side * 1.4, 1, 3.4, WOOD, Enum.Material.Wood)
		piece(Vector3.new(0.25, 1.4, 0.25), side * 1.4, 1, -0.4, WOOD, Enum.Material.Wood)
	end
	piece(Vector3.new(3, 0.3, 4.6), 0, 1.2, 1.3, WOOD, Enum.Material.WoodPlanks)
	piece(Vector3.new(2.4, 1.2, 2.4), 0, 2, 0.6, colour, Enum.Material.Fabric) -- the load
	piece(Vector3.new(3.1, 0.3, 0.3), 0, 2.6, 3.5, WOOD, Enum.Material.Wood) -- handle
	-- The driver, standing at the back in a warm coat.
	piece(Vector3.new(1.4, 1.8, 1), 0, 2.6, 4, colour, Enum.Material.Fabric)
	piece(Vector3.new(1.2, 1.2, 1.2), 0, 4.1, 4, FUR, Enum.Material.Fabric, Enum.PartType.Ball)
	piece(Vector3.new(0.7, 0.7, 0.3), 0, 4.1, 3.45, rgb(230, 185, 150))
	-- Six huskies, two by two, on a line.
	piece(Vector3.new(0.12, 0.12, 9), 0, 1.3, -5.6, DARK)
	for row = 0, 2 do
		for side = -1, 1, 2 do
			local x, z = side * 1.25, -3.6 - row * 3
			local coat = if (row + side) % 2 == 0 then rgb(120, 125, 140) else rgb(70, 70, 80)
			local dog = {
				piece(Vector3.new(0.9, 0.9, 1.9), x, 1.25, z, coat),
				piece(Vector3.new(0.75, 0.75, 0.8), x, 1.9, z - 1.15, coat),
				piece(Vector3.new(0.45, 0.4, 0.5), x, 1.75, z - 1.7, FUR),
				piece(Vector3.new(0.2, 0.9, 0.2), x, 2, z + 1.05, FUR),
			}
			for _, leg in { { -0.3, -0.7 }, { 0.3, -0.7 }, { -0.3, 0.7 }, { 0.3, 0.7 } } do
				table.insert(dog, piece(Vector3.new(0.22, 0.9, 0.22), x + leg[1], 0.45, z + leg[2], FUR))
			end
			for _, part in dog do part.dog = row * 2 + side end
		end
	end
end

local function snowmobile(piece, colour)
	piece(Vector3.new(2.2, 0.9, 4.6), 0, 1.3, 0.6, colour)
	piece(Vector3.new(2.2, 0.9, 1.6), 0, 1.3, -2.5, colour, nil, nil, "WedgePart")
	piece(Vector3.new(1.4, 0.4, 2.6), 0, 1.95, 1.4, DARK, Enum.Material.Fabric) -- seat
	piece(Vector3.new(1.8, 0.7, 4.2), 0, 0.55, 1.1, DARK, Enum.Material.Rubber) -- track
	for side = -1, 1, 2 do
		piece(Vector3.new(0.45, 0.2, 2.8), side * 1.5, 0.15, -2.2, rgb(200, 205, 215), Enum.Material.Metal) -- skis
		piece(Vector3.new(0.2, 0.9, 0.2), side * 1.3, 0.6, -2.2, DARK)
	end
	piece(Vector3.new(2.6, 0.2, 0.2), 0, 2.5, -0.9, DARK)
	piece(Vector3.new(1.3, 1.6, 0.9), 0, 3, 0.6, rgb(230, 70, 60), Enum.Material.Fabric)
	piece(Vector3.new(1.2, 1.2, 1.2), 0, 4.3, 0.4, rgb(245, 245, 250), nil, Enum.PartType.Ball)
	piece(Vector3.new(0.9, 0.4, 0.3), 0, 4.3, -0.15, DARK, Enum.Material.Glass)
	piece(Vector3.new(0.9, 0.4, 0.2), 0, 1.5, -3.2, rgb(255, 245, 190), Enum.Material.Neon)
end

-- kind is "sled" or "snowmobile".
function SledBody.new(kind, colour, name)
	local model = Instance.new("Model")
	model.Name = name
	local pieces = {}
	if kind == "sled" then sled(maker(model, pieces), colour) else snowmobile(maker(model, pieces), colour) end

	-- A puff of snow behind.
	local back = pieces[1].part
	local powder = Instance.new("ParticleEmitter")
	powder.Texture = "rbxasset://textures/particles/smoke_main.dds"
	powder.Color = ColorSequence.new(Color3.new(1, 1, 1))
	powder.Size = NumberSequence.new(0.8, 3.5)
	powder.Transparency = NumberSequence.new(0.4, 1)
	powder.Lifetime = NumberRange.new(0.4, 0.8)
	powder.Speed = NumberRange.new(1, 4)
	powder.SpreadAngle = Vector2.new(50, 50)
	powder.Rate, powder.Enabled = 30, false
	powder.Parent = back

	local run, lastAt = 0, nil
	local car = { model = model }
	function car.place(x, z, heading, _steer, _boosting, _drifting)
		local base = CFrame.new(x, 0.2, z) * CFrame.Angles(0, heading, 0)
		local moved = 0
		if lastAt then moved = math.sqrt((x - lastAt.X) ^ 2 + (z - lastAt.Y) ^ 2) end
		lastAt = Vector2.new(x, z)
		if moved < 20 then run = (run + moved * 0.55) % (2 * math.pi) end
		powder.Enabled = moved > 0.2
		for _, piece in pieces do
			-- Running dogs bob up and down.
			local bob = if piece.dog then math.max(0, math.sin(run * 2 + piece.dog * 1.7)) * 0.45 else 0
			piece.part.CFrame = base * CFrame.new(0, bob, 0) * piece.offset
		end
	end
	return car
end

return SledBody

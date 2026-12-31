-- The toy car's looks. Used for your own car and for everyone else's. Forward is -Z.
local CarBody = {}
local rgb = Color3.fromRGB

local CREAM, DARK = rgb(245, 240, 225), rgb(35, 35, 40)

function CarBody.new(colour, name)
	local model = Instance.new("Model")
	model.Name = name
	local function piece(size, offset, shade, material, shape, kind)
		local p = Instance.new(kind or "Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		if shape then p.Shape = shape end
		p.Size, p.CFrame, p.Color = size, offset, shade
		p.Material = material or Enum.Material.SmoothPlastic
		p.Parent = model
		return p
	end
	local function paintwork(size, offset, kind)
		local p = piece(size, offset, colour, Enum.Material.SmoothPlastic, nil, kind)
		p.Reflectance = 0.12 -- a toy-like shine
		return p
	end

	local body = paintwork(Vector3.new(4.2, 1.1, 5), CFrame.new(0, 1.55, 0.3))
	model.PrimaryPart = body
	body.PivotOffset = CFrame.new(0, -1.55, -0.3) -- the pivot is on the ground
	-- A sloping nose, a rounded tail and wheel arches.
	paintwork(Vector3.new(4.2, 1.1, 1.6), CFrame.new(0, 1.55, -3), "WedgePart")
	paintwork(Vector3.new(4.2, 1.1, 0.9), CFrame.new(0, 1.55, 3.25) * CFrame.Angles(0, math.pi, 0), "WedgePart")
	for _, z in { -2.3, 2.4 } do
		for side = -1, 1, 2 do
			paintwork(Vector3.new(0.9, 0.5, 2.7), CFrame.new(side * 2.35, 2.35, z))
		end
	end
	-- Sills, bumpers, racing stripes.
	piece(Vector3.new(4.3, 0.35, 3), CFrame.new(0, 0.95, 0), DARK)
	piece(Vector3.new(4.4, 0.45, 0.5), CFrame.new(0, 1.05, -3.85), DARK)
	piece(Vector3.new(4.4, 0.45, 0.5), CFrame.new(0, 1.05, 3.75), DARK)
	for side = -1, 1, 2 do
		piece(Vector3.new(0.45, 0.04, 3.2), CFrame.new(side * 0.55, 2.12, -0.6), CREAM)
	end
	-- Cab: sloped front and back windows under a cream roof.
	local function glass(size, offset, kind)
		local p = piece(size, offset, rgb(60, 105, 135), Enum.Material.Glass, nil, kind)
		p.Reflectance = 0.25
	end
	glass(Vector3.new(3.3, 1.2, 1.1), CFrame.new(0, 2.7, -0.55), "WedgePart")
	glass(Vector3.new(3.3, 1.2, 2), CFrame.new(0, 2.7, 1))
	glass(Vector3.new(3.3, 1.2, 0.8), CFrame.new(0, 2.7, 2.4) * CFrame.Angles(0, math.pi, 0), "WedgePart")
	piece(Vector3.new(3.45, 0.3, 2.1), CFrame.new(0, 3.42, 1), CREAM)
	for side = -1, 1, 2 do
		piece(Vector3.new(0.25, 0.9, 0.25), CFrame.new(side * 1.5, 2.55, 3), DARK) -- spoiler posts
		local lamp = piece(Vector3.new(0.8, 0.45, 0.2), CFrame.new(side * 1.3, 1.6, -3.55), rgb(255, 245, 190), Enum.Material.Neon)
		local beam = Instance.new("SpotLight")
		beam.Name = "Headlight" -- switched on by the weather script after dark
		beam.Face, beam.Angle, beam.Range, beam.Brightness = Enum.NormalId.Front, 75, 60, 3
		beam.Color, beam.Enabled = rgb(255, 240, 200), false
		beam.Parent = lamp
		piece(Vector3.new(1, 0.3, 0.15), CFrame.new(side * 1.3, 1.65, 3.75), rgb(235, 45, 40), Enum.Material.Neon)
		piece(Vector3.new(0.5, 0.35, 0.4), CFrame.new(side * 1.95, 2.45, -0.9), colour) -- mirrors
	end
	piece(Vector3.new(4.6, 0.25, 1), CFrame.new(0, 3.05, 3.2), CREAM)

	local wheels = {}
	for _, at in { { -2.4, -2.3 }, { 2.4, -2.3 }, { -2.4, 2.4 }, { 2.4, 2.4 } } do
		local tyre = piece(Vector3.new(1.1, 2.3, 2.3), CFrame.new(at[1], 1.15, at[2]), DARK, Enum.Material.Rubber,
			Enum.PartType.Cylinder)
		local hub = piece(Vector3.new(1.2, 1.3, 1.3), tyre.CFrame, rgb(205, 210, 220), Enum.Material.Metal,
			Enum.PartType.Cylinder)
		local spoke = piece(Vector3.new(1.26, 1.2, 0.25), tyre.CFrame, DARK)
		table.insert(wheels, { tyre = tyre, hub = hub, spoke = spoke,
			offset = body.CFrame:ToObjectSpace(tyre.CFrame).Position, front = at[2] < 0 })
	end
	local flame = piece(Vector3.new(1.4, 0.9, 2), CFrame.new(0, 1.4, 4.8), rgb(255, 170, 40), Enum.Material.Neon)
	flame.Transparency = 1

	-- Tyre smoke while drifting, one puff maker behind each back wheel.
	local smoke = {}
	for side = -1, 1, 2 do
		local anchor = Instance.new("Attachment")
		anchor.Position = Vector3.new(side * 2.4, -1.2, 3)
		anchor.Parent = body
		local puffs = Instance.new("ParticleEmitter")
		puffs.Texture = "rbxasset://textures/particles/smoke_main.dds"
		puffs.Color = ColorSequence.new(rgb(235, 230, 220))
		puffs.Size = NumberSequence.new(1.2, 4.5)
		puffs.Transparency = NumberSequence.new(0.45, 1)
		puffs.Lifetime = NumberRange.new(0.5, 0.9)
		puffs.Speed = NumberRange.new(2, 5)
		puffs.SpreadAngle = Vector2.new(40, 40)
		puffs.Rate = 40
		puffs.Enabled = false
		puffs.Parent = anchor
		table.insert(smoke, puffs)
	end

	local spin, lastAt = 0, nil
	local car = { model = model }
	function car.place(x, z, heading, steer, boosting, drifting)
		model:PivotTo(CFrame.new(x, 0.2, z) * CFrame.Angles(0, heading, 0))
		-- The wheels turn as far as the car has moved.
		if lastAt then
			local moved = math.sqrt((x - lastAt.X) ^ 2 + (z - lastAt.Y) ^ 2)
			if moved < 20 then spin = (spin + moved / 1.15) % (2 * math.pi) end
		end
		lastAt = Vector2.new(x, z)
		for _, wheel in wheels do
			local at = body.CFrame * CFrame.new(wheel.offset) * CFrame.Angles(0, if wheel.front then steer else 0, 0)
				* CFrame.Angles(-spin, 0, 0)
			wheel.tyre.CFrame, wheel.hub.CFrame, wheel.spoke.CFrame = at, at, at
		end
		flame.Transparency = if boosting then 0 else 1
		flame.Size = Vector3.new(1.4, 0.9, 1.6 + math.random() * 1.2)
		flame.CFrame = body.CFrame * CFrame.new(0, -0.15, 3.9 + flame.Size.Z / 2)
		for _, puffs in smoke do puffs.Enabled = drifting == true end
	end
	return car
end

return CarBody

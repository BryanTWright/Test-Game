-- The toy car's looks. Used for your own car and for everyone else's. Forward is -Z.
local CarBody = {}
local rgb = Color3.fromRGB

function CarBody.new(colour, name)
	local model = Instance.new("Model")
	model.Name = name
	local function piece(size, offset, shade, material, shape)
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		if shape then p.Shape = shape end
		p.Size, p.CFrame, p.Color = size, offset, shade
		p.Material = material or Enum.Material.SmoothPlastic
		p.Parent = model
		return p
	end
	local body = piece(Vector3.new(4.2, 1.2, 7), CFrame.new(0, 1.5, 0), colour)
	model.PrimaryPart = body
	body.PivotOffset = CFrame.new(0, -1.5, 0) -- the pivot is on the ground
	piece(Vector3.new(3.4, 1.3, 3), CFrame.new(0, 2.7, 0.6), rgb(245, 240, 225))
	piece(Vector3.new(3.1, 0.9, 0.2), CFrame.new(0, 2.75, -0.95), rgb(70, 120, 150), Enum.Material.Glass)
	piece(Vector3.new(4.6, 0.3, 1), CFrame.new(0, 2.6, 3.4), rgb(245, 240, 225))
	for side = -1, 1, 2 do
		piece(Vector3.new(0.8, 0.4, 0.2), CFrame.new(side * 1.3, 1.6, -3.55), rgb(255, 245, 190), Enum.Material.Neon)
	end
	local wheels = {}
	for _, at in { { -2.4, -2.3 }, { 2.4, -2.3 }, { -2.4, 2.4 }, { 2.4, 2.4 } } do
		local wheel = piece(Vector3.new(1.1, 2.2, 2.2), CFrame.new(at[1], 1.1, at[2]), rgb(35, 35, 40), nil,
			Enum.PartType.Cylinder)
		table.insert(wheels, { part = wheel, offset = body.CFrame:ToObjectSpace(wheel.CFrame).Position, front = at[2] < 0 })
	end
	local flame = piece(Vector3.new(1.4, 0.9, 2), CFrame.new(0, 1.4, 4.6), rgb(255, 170, 40), Enum.Material.Neon)
	flame.Transparency = 1

	local car = { model = model }
	function car.place(x, z, heading, steer, boosting)
		model:PivotTo(CFrame.new(x, 0.2, z) * CFrame.Angles(0, heading, 0))
		for _, wheel in wheels do
			wheel.part.CFrame = body.CFrame * CFrame.new(wheel.offset)
				* CFrame.Angles(0, if wheel.front then steer else 0, 0)
		end
		flame.Transparency = if boosting then 0 else 1
		flame.CFrame = body.CFrame * CFrame.new(0, -0.1, 4.6)
	end
	return car
end

return CarBody

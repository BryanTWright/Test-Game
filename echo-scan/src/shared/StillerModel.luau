-- Our three original monsters: the Hollow (tall, crowned with broken branches),
-- the Prowler (a hunched stone beast) and the Shroud (hooded, with long fingers). Each has a resting and a reaching pose.
local StillerModel = {}

local STONE = Color3.fromRGB(128, 130, 124)
local DARK = Color3.fromRGB(58, 60, 62)
local BONE = Color3.fromRGB(196, 188, 168)
local EYE = Color3.fromRGB(235, 245, 225)

local function at(x, y, z, rx, ry, rz)
	return CFrame.new(x, y, z) * CFrame.Angles(math.rad(rx or 0), math.rad(ry or 0), math.rad(rz or 0))
end

-- Each row: name, size, colour, resting place, reaching place (both from the torso).
local SHAPES = {
	Hollow = {
		{ "Torso", Vector3.new(2, 3, 1.3), STONE, at(0, 0, 0) },
		{ "Wrap", Vector3.new(2.4, 2.6, 1.6), DARK, at(0, -2.1, 0) },
		{ "Hump", Vector3.new(2.6, 1.1, 1.7), DARK, at(0, 1.5, 0.3, -12) },
		{ "Mask", Vector3.new(1.3, 2.1, 0.9), BONE, at(0, 2.9, -0.3, 0, 0, 6), at(0, 2.7, -0.8, 14, 0, -18) },
		{ "Crack", Vector3.new(0.12, 1.7, 0.1), DARK, at(0.15, 2.9, -0.78, 0, 0, 14), at(0.15, 2.7, -1.3, 14, 0, -10) },
		{ "Eye", Vector3.new(0.34, 0.1, 0.1), EYE, at(-0.3, 3.2, -0.8), at(-0.3, 3, -1.33, 14, 0, -18) },
		{ "Eye", Vector3.new(0.34, 0.1, 0.1), EYE, at(0.36, 3.15, -0.8), at(0.36, 3.05, -1.33, 14, 0, -18) },
		{ "Branch", Vector3.new(0.22, 2, 0.22), DARK, at(-0.7, 4.5, 0, 0, 0, 28) },
		{ "Branch", Vector3.new(0.18, 1.2, 0.18), DARK, at(-1.4, 4.8, 0, 0, 0, 70) },
		{ "Branch", Vector3.new(0.22, 1.6, 0.22), DARK, at(0.6, 4.4, 0.1, 0, 0, -22) },
		{ "Branch", Vector3.new(0.16, 1, 0.16), DARK, at(1.1, 4.4, 0.1, 0, 0, -75) },
		{ "Arm", Vector3.new(0.45, 5, 0.45), STONE, at(-1.45, -0.9, 0, 0, 0, -5), at(-1.3, 1.2, -2.3, 82, -8, 0) },
		{ "Arm", Vector3.new(0.45, 5, 0.45), STONE, at(1.45, -0.9, 0, 0, 0, 5), at(1.3, 0.6, -2.3, 96, 8, 0) },
		{ "Claw", Vector3.new(0.16, 1.1, 0.16), BONE, at(-1.8, -3.8, -0.2, 20), at(-1.9, 1.5, -5, 75, -25) },
		{ "Claw", Vector3.new(0.16, 1.2, 0.16), BONE, at(-1.55, -3.9, -0.2, 20), at(-1.45, 1.55, -5.1, 90) },
		{ "Claw", Vector3.new(0.16, 1.1, 0.16), BONE, at(1.8, -3.8, -0.2, 20), at(1.9, 0.35, -5, 100, 25) },
		{ "Claw", Vector3.new(0.16, 1.2, 0.16), BONE, at(1.55, -3.9, -0.2, 20), at(1.45, 0.3, -5.1, 90) },
		-- ribs, shoulders, finger joints, tatters and legs
		{ "Rib", Vector3.new(1.9, 0.14, 0.14), BONE, at(0, 0.7, -0.72, 0, 0, -4) },
		{ "Rib", Vector3.new(1.7, 0.14, 0.14), BONE, at(0, 0.2, -0.72, 0, 0, 4) },
		{ "Rib", Vector3.new(1.5, 0.14, 0.14), BONE, at(0, -0.3, -0.72, 0, 0, -4) },
		{ "Shoulder", Vector3.new(0.9, 0.8, 1), STONE, at(-1.35, 1.25, 0, 0, 0, 20) },
		{ "Elbow", Vector3.new(0.65, 0.65, 0.65), DARK, at(-1.55, -1, 0), at(-1.3, 1.1, -2.1) },
		{ "Claw", Vector3.new(0.13, 0.9, 0.13), BONE, at(-2.05, -3.6, -0.1, 20, 0, -18), at(-2.3, 1.5, -4.8, 70, -45) },
		{ "Leg", Vector3.new(0.4, 1.4, 0.4), DARK, at(-0.55, -2.9, 0.1, 0, 0, -6) },
		{ "Shoulder", Vector3.new(0.9, 0.8, 1), STONE, at(1.35, 1.25, 0, 0, 0, -20) },
		{ "Elbow", Vector3.new(0.65, 0.65, 0.65), DARK, at(1.55, -1, 0), at(1.3, 1.1, -2.1) },
		{ "Claw", Vector3.new(0.13, 0.9, 0.13), BONE, at(2.05, -3.6, -0.1, 20, 0, 18), at(2.3, 0.4, -4.8, 70, 45) },
		{ "Leg", Vector3.new(0.4, 1.4, 0.4), DARK, at(0.55, -2.9, 0.1, 0, 0, 6) },
		{ "Tatter", Vector3.new(0.45, 2.2, 0.08), DARK, at(-1.1, -2.4, -0.6, 0, 0, 8) },
		{ "Tatter", Vector3.new(0.45, 1.6, 0.08), DARK, at(-0.4, -2.8, -0.8, 0, 0, -4) },
		{ "Tatter", Vector3.new(0.45, 2, 0.08), DARK, at(0.5, -2.5, -0.8, 0, 0, 3) },
		{ "Tatter", Vector3.new(0.45, 1.5, 0.08), DARK, at(1.1, -2.7, -0.5, 0, 0, -9) },
		{ "Tatter", Vector3.new(0.45, 3, 0.08), DARK, at(0, -1.8, 0.9, 0, 0, 0) },
	},
	Prowler = {
		{ "Torso", Vector3.new(2.4, 2.2, 2.8), DARK, at(0, 0, 0, 18) },
		{ "Haunch", Vector3.new(2.6, 2, 1.8), STONE, at(0, -1, 1.7) },
		{ "Neck", Vector3.new(1.1, 2, 1.1), DARK, at(0, 1.2, -1.4, -30), at(0, 1.4, -1.6, -40) },
		{ "Mask", Vector3.new(1.4, 1.1, 1.2), BONE, at(0, 2.2, -2), at(0, 2.5, -2.4, -8) },
		{ "Snout", Vector3.new(0.9, 0.55, 1.6), BONE, at(0, 2, -3.2, 10), at(0, 2.5, -3.6, -14) },
		{ "Jaw", Vector3.new(0.7, 0.25, 1.4), BONE, at(0, 1.6, -3, 10), at(0, 1.2, -3.1, 30) },
		{ "Eye", Vector3.new(0.28, 0.16, 0.1), EYE, at(-0.4, 2.45, -2.62), at(-0.4, 2.7, -3.02) },
		{ "Eye", Vector3.new(0.28, 0.16, 0.1), EYE, at(0.4, 2.45, -2.62), at(0.4, 2.7, -3.02) },
		{ "Spine", Vector3.new(0.25, 1.5, 0.25), BONE, at(0, 1.8, -0.5, 30) },
		{ "Spine", Vector3.new(0.25, 1.8, 0.25), BONE, at(0, 1.6, 0.4, 40) },
		{ "Spine", Vector3.new(0.22, 1.3, 0.22), BONE, at(0, 0.9, 1.4, 50) },
		{ "Arm", Vector3.new(0.6, 3.4, 0.6), STONE, at(-1.3, -1.5, -1, 8), at(-1.4, 0.2, -2.4, 70) },
		{ "Arm", Vector3.new(0.6, 3.4, 0.6), STONE, at(1.3, -1.5, -1, 8), at(1.4, -1.2, -1.6, 35) },
		{ "Paw", Vector3.new(0.9, 0.4, 1.2), BONE, at(-1.3, -3, -1.5), at(-1.4, 0.9, -4.1, -25) },
		{ "Paw", Vector3.new(0.9, 0.4, 1.2), BONE, at(1.3, -3, -1.5), at(1.4, -2.4, -2.9, 10) },
		{ "Leg", Vector3.new(0.8, 2, 0.9), DARK, at(-1, -2.2, 1.9, -15) },
		{ "Leg", Vector3.new(0.8, 2, 0.9), DARK, at(1, -2.2, 1.9, -15) },
		-- teeth, ribs, shoulder stones, claws and tail
		{ "Tooth", Vector3.new(0.09, 0.45, 0.09), EYE, at(-0.34, 1.72, -3.6, 10), at(-0.34, 2.2, -4.0, -14) },
		{ "Tooth", Vector3.new(0.09, 0.3, 0.09), EYE, at(-0.17, 1.72, -3.85, 10), at(-0.17, 2.2, -4.25, -14) },
		{ "Tooth", Vector3.new(0.09, 0.3, 0.09), EYE, at(0.17, 1.72, -3.85, 10), at(0.17, 2.2, -4.25, -14) },
		{ "Tooth", Vector3.new(0.09, 0.45, 0.09), EYE, at(0.34, 1.72, -3.6, 10), at(0.34, 2.2, -4.0, -14) },
		{ "Rib", Vector3.new(0.14, 1.4, 0.18), BONE, at(-1.25, -0.1, -0.7, 30, 0, -8) },
		{ "Rib", Vector3.new(0.14, 1.4, 0.18), BONE, at(-1.25, -0.25, -0.09999999999999998, 30, 0, -8) },
		{ "Rib", Vector3.new(0.14, 1.4, 0.18), BONE, at(-1.25, -0.4, 0.5, 30, 0, -8) },
		{ "Shoulder", Vector3.new(1, 1.1, 1.2), STONE, at(-1.15, 0.4, -0.9, 20, 0, 18) },
		{ "Horn", Vector3.new(0.2, 1.3, 0.2), DARK, at(-0.6, 3, -1.6, 45, 0, 20), at(-0.6, 3.3, -2, 45, 0, 20) },
		{ "Claw", Vector3.new(0.1, 0.12, 0.6), BONE, at(-1.58, -3.1, -2.3), at(-1.68, 0.9, -4.85, -25) },
		{ "Claw", Vector3.new(0.1, 0.12, 0.6), BONE, at(-1.30, -3.1, -2.3), at(-1.40, 0.9, -4.85, -25) },
		{ "Claw", Vector3.new(0.1, 0.12, 0.6), BONE, at(-1.02, -3.1, -2.3), at(-1.12, 0.9, -4.85, -25) },
		{ "Rib", Vector3.new(0.14, 1.4, 0.18), BONE, at(1.25, -0.1, -0.7, 30, 0, 8) },
		{ "Rib", Vector3.new(0.14, 1.4, 0.18), BONE, at(1.25, -0.25, -0.09999999999999998, 30, 0, 8) },
		{ "Rib", Vector3.new(0.14, 1.4, 0.18), BONE, at(1.25, -0.4, 0.5, 30, 0, 8) },
		{ "Shoulder", Vector3.new(1, 1.1, 1.2), STONE, at(1.15, 0.4, -0.9, 20, 0, -18) },
		{ "Horn", Vector3.new(0.2, 1.3, 0.2), DARK, at(0.6, 3, -1.6, 45, 0, -20), at(0.6, 3.3, -2, 45, 0, -20) },
		{ "Claw", Vector3.new(0.1, 0.12, 0.6), BONE, at(1.02, -3.1, -2.3), at(1.12, -2.4, -3.65, -25) },
		{ "Claw", Vector3.new(0.1, 0.12, 0.6), BONE, at(1.30, -3.1, -2.3), at(1.40, -2.4, -3.65, -25) },
		{ "Claw", Vector3.new(0.1, 0.12, 0.6), BONE, at(1.58, -3.1, -2.3), at(1.68, -2.4, -3.65, -25) },
		{ "Tail", Vector3.new(0.6, 0.6, 1.3), STONE, at(0, -0.9, 3, 10) },
		{ "Tail", Vector3.new(0.45, 0.45, 1.3), STONE, at(0, -0.6, 4, 22) },
		{ "Tail", Vector3.new(0.3, 0.3, 1.3), STONE, at(0, -0.1, 4.8, 34) },
	},
	-- The Shroud is sculpted (tools/make_shroud.py). These unseen boxes are all the world
	-- needs: they say roughly where it is, and the scanner works out the true shape.
	Shroud = {
		{ "Torso", Vector3.new(2, 2, 1.8), STONE, at(0, 0, 0) },
		{ "Body", Vector3.new(4.2, 3, 3.8), STONE, at(0, -2, 0) },
		{ "Head", Vector3.new(3, 2.8, 2.8), DARK, at(0, 2.4, -0.2) },
		{ "Arms", Vector3.new(4, 3, 4), BONE, at(0, 0.6, -2.4) },
	},
}

StillerModel.Kinds = { "Hollow", "Prowler", "Shroud" }
local SCULPTED = { Shroud = true }

function StillerModel.pose(model, awake)
	local torso = model.PrimaryPart
	for _, p in model:GetChildren() do
		local offset = p:GetAttribute(if awake then "Reach" else "Rest")
		if offset then p.CFrame = torso.CFrame * offset end
		if p.Name == "Eye" then p.Transparency = if awake then 0 else 1 end
	end
end

-- makePart(model, size, position) returns a new anchored part.
function StillerModel.build(kind, parent, base, makePart)
	local model = Instance.new("Model")
	model.Name = "Statue"
	local centre = CFrame.new(base + Vector3.new(0, 3.4, 0))
	for _, row in SHAPES[kind] do
		local name, size, colour, rest, reach = table.unpack(row)
		local p = makePart(model, size, centre.Position)
		p.Name = name
		p.Color = colour
		p.Material = if name == "Eye" then Enum.Material.Neon else Enum.Material.Slate
		p.CanCollide = false
		p.CFrame = centre * rest
		if SCULPTED[kind] then p.Transparency = 1 end
		-- Uneven stone, so no two look quite the same.
		if colour == STONE or colour == DARK then
			p.Color = colour:Lerp(Color3.new(0, 0, 0), math.random() * 0.25)
		end
		-- The torso is what everything else is measured from, so it never poses.
		if name == "Torso" then
			model.PrimaryPart = p
			p.CFrame = centre
		else
			p:SetAttribute("Rest", rest)
			p:SetAttribute("Reach", reach or rest)
		end
	end
	if SCULPTED[kind] then model:SetAttribute("Sculpt", kind) end
	StillerModel.pose(model, false)
	model.Parent = parent
	return model
end

-- A sculpted monster you can see, for the lobby: two wedges make each triangle.
local SHADES = { STONE, BONE, DARK, Color3.fromRGB(232, 226, 204), Color3.fromRGB(255, 244, 180), Color3.fromRGB(8, 7, 7) }
local THICK = 0.05

local function wedge(model, colour, shade, size, place)
	local p = Instance.new("WedgePart")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Material = if shade == 5 then Enum.Material.Neon elseif shade == 6 then Enum.Material.SmoothPlastic else Enum.Material.Slate
	p.Color = colour
	p.Size = size
	p.CFrame = place
	p.Parent = model
end

local function triangle(model, centre, shade, a, b, c)
	local ab, ac, bc = b - a, c - a, c - b
	local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
	-- Put the longest side opposite a.
	if abd > acd and abd > bcd then
		a, c = c, a
	elseif acd > bcd and acd > abd then
		a, b = b, a
	end
	ab, ac, bc = b - a, c - a, c - b
	local right = ac:Cross(ab).Unit
	local up = bc:Cross(right).Unit
	local back = bc.Unit
	local height = math.abs(ab:Dot(up))
	local colour = SHADES[shade]
	wedge(model, colour, shade, Vector3.new(THICK, height, math.abs(ab:Dot(back))),
		centre * CFrame.fromMatrix((a + b) / 2, right, up, back))
	wedge(model, colour, shade, Vector3.new(THICK, height, math.abs(ac:Dot(back))),
		centre * CFrame.fromMatrix((a + c) / 2, -right, up, -back))
end

-- Call on a model made by build. triangles comes from SculptRay.decode.
function StillerModel.solid(model, triangles)
	local centre = model.PrimaryPart.CFrame
	for _, t in triangles do
		triangle(model, centre, t.shade, Vector3.new(t[1], t[2], t[3]), Vector3.new(t[4], t[5], t[6]), Vector3.new(t[7], t[8], t[9]))
	end
end

return StillerModel

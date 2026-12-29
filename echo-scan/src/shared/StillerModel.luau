-- Our two original monsters: the Hollow (tall, crowned with broken branches)
-- and the Prowler (a hunched stone beast). Each has a resting and a reaching pose.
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
	},
}

StillerModel.Kinds = { "Hollow", "Prowler" }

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
		-- The torso is what everything else is measured from, so it never poses.
		if name == "Torso" then
			model.PrimaryPart = p
			p.CFrame = centre
		else
			p:SetAttribute("Rest", rest)
			p:SetAttribute("Reach", reach or rest)
		end
	end
	-- A weak, cold glow so the shape shows when you are close.
	local glow = Instance.new("PointLight")
	glow.Color = Color3.fromRGB(176, 190, 188)
	glow.Brightness = 0.8
	glow.Range = 8
	glow.Parent = model.PrimaryPart
	StillerModel.pose(model, false)
	model.Parent = parent
	return model
end

return StillerModel

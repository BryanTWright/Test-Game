-- The Lantern Moth: our explorers' ship. Broad folded wings and a lamp at the nose.
local Ship = {}

local HULL = Color3.fromRGB(96, 92, 80)
local TRIM = Color3.fromRGB(150, 122, 78)
local WING = Color3.fromRGB(62, 74, 78)
local AMBER = Color3.fromRGB(236, 200, 130)

-- deck is the centre of the floor. The open side faces -Z, toward the lobby.
function Ship.build(folder, makePart, deck)
	local function add(size, offset, colour, rz, material)
		local p = makePart(folder, size, deck + offset)
		p.CFrame = CFrame.new(deck + offset) * CFrame.Angles(0, 0, math.rad(rz or 0))
		p.Color = colour
		p.Material = material or Enum.Material.Metal
		return p
	end
	add(Vector3.new(18, 0.6, 14), Vector3.new(0, 0.6, 0), HULL, 0, Enum.Material.DiamondPlate)
	for _, side in { -1, 1 } do
		add(Vector3.new(0.6, 2, 14), Vector3.new(side * 9, 1.8, 0), TRIM)
		-- Three layered wing plates on each side.
		for layer = 1, 3 do
			add(Vector3.new(9 - layer, 0.4, 12 - layer * 2.5),
				Vector3.new(side * (11 + layer * 2.6), 3 + layer * 1.7, 1 + layer), WING, side * (16 + layer * 7))
		end
		add(Vector3.new(1, 9, 1), Vector3.new(side * 8, 5, 6.5), TRIM)
		add(Vector3.new(0.3, 5, 0.3), Vector3.new(side * 2.5, 13.5, 7), TRIM, side * -30)
	end
	add(Vector3.new(17, 7, 1), Vector3.new(0, 4.2, 7), HULL)
	add(Vector3.new(10, 3, 1.4), Vector3.new(0, 9, 7), HULL)
	local lamp = add(Vector3.new(3, 3, 3), Vector3.new(0, 11.5, 7), AMBER, 0, Enum.Material.Neon)
	lamp.Shape = Enum.PartType.Ball
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = AMBER, 30, 1.2
	light.Parent = lamp
	for x = -6, 6, 4 do
		add(Vector3.new(1.4, 1.4, 0.3), Vector3.new(x, 4.5, 6.4), AMBER, 45, Enum.Material.Neon)
	end

	local sign = Instance.new("BillboardGui")
	sign.Size = UDim2.fromOffset(280, 44)
	sign.StudsOffset = Vector3.new(0, 4, 0)
	sign.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3 = AMBER
	label.Font = Enum.Font.Antique
	label.TextScaled = true
	label.Text = "THE LANTERN MOTH - BOARD HERE"
	label.Parent = sign
	sign.Parent = lamp
end

return Ship

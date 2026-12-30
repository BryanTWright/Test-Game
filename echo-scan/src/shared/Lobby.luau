-- The expedition camp: spawn in the middle, supply stall to the west, the
-- training camp to the east, the Lantern Moth to the north, and our two monsters on display to the south.
local Roles = require(script.Parent.Roles)

local Lobby = {}

local STONE = Color3.fromRGB(72, 74, 70)
local WOOD = Color3.fromRGB(110, 86, 58)
local CLOTH = Color3.fromRGB(122, 104, 74)
local AMBER = Color3.fromRGB(236, 200, 130)

Lobby.Size = 110
Lobby.Deck = Vector3.new(0, 0, 38)   -- the ship, from the lobby centre
Lobby.Stall = Vector3.new(-34, 0, 0) -- the store
Lobby.Camp = Vector3.new(34, 0, 0)   -- the training camp
-- In the same order as StillerModel.Kinds.
Lobby.MonsterTips = {
	"HOLLOW\nKeep looking at it and it cannot move.",
	"PROWLER\nWatch it too. Creaky boards wake it.",
	"SHROUD\nWho is under the hood? Do not look away.",
}

-- Returns the prompts on the role tables, by role key. The server decides what they do.
function Lobby.build(folder, makePart, origin)
	local function add(size, offset, colour, material)
		local p = makePart(folder, size, origin + offset)
		p.Color = colour
		p.Material = material or Enum.Material.Slate
		return p
	end
	local function lamp(offset)
		add(Vector3.new(0.5, 7, 0.5), offset + Vector3.new(0, 4, 0), WOOD, Enum.Material.Wood)
		local bulb = add(Vector3.new(1.2, 1.2, 1.2), offset + Vector3.new(0, 8, 0), AMBER, Enum.Material.Neon)
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness = AMBER, 26, 1.1
		light.Parent = bulb
	end
	local function sign(target, words, height, size)
		local board = Instance.new("BillboardGui")
		board.Size = size or UDim2.fromOffset(220, 36)
		board.StudsOffset = Vector3.new(0, height, 0)
		board.LightInfluence = 0
		board.MaxDistance = 120
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.TextColor3 = AMBER
		label.Font = Enum.Font.Antique
		label.TextScaled = true
		label.Text = words
		label.Parent = board
		board.Parent = target
	end

	local half = Lobby.Size / 2
	add(Vector3.new(Lobby.Size, 1, Lobby.Size), Vector3.zero, STONE, Enum.Material.Cobblestone)
	for _, side in { -1, 1 } do
		add(Vector3.new(1, 9, Lobby.Size), Vector3.new(side * half, 4.5, 0), STONE, Enum.Material.Brick)
		add(Vector3.new(Lobby.Size, 9, 1), Vector3.new(0, 4.5, side * half), STONE, Enum.Material.Brick)
	end
	-- Paths from the middle to the ship, the stall and the camp.
	add(Vector3.new(6, 0.1, 26), Vector3.new(0, 0.56, 17), WOOD, Enum.Material.WoodPlanks).CanCollide = false
	add(Vector3.new(26, 0.1, 6), Vector3.new(-15, 0.56, 0), WOOD, Enum.Material.WoodPlanks).CanCollide = false
	add(Vector3.new(26, 0.1, 6), Vector3.new(15, 0.56, 0), WOOD, Enum.Material.WoodPlanks).CanCollide = false
	for _, spot in { Vector3.new(-8, 0, 8), Vector3.new(8, 0, 8), Vector3.new(8, 0, 26), Vector3.new(-8, 0, 26),
		Vector3.new(-22, 0, -9), Vector3.new(-22, 0, 9), Vector3.new(26, 0, -7), Vector3.new(26, 0, 7),
		Vector3.new(20, 0, -14), Vector3.new(-14, 0, -24) } do
		lamp(spot)
	end

	-- Supply stall: counter, posts, striped roof and a few goods on show.
	local stall = Lobby.Stall
	local counter = add(Vector3.new(3, 3, 12), stall + Vector3.new(0, 2, 0), WOOD, Enum.Material.WoodPlanks)
	for _, z in { -7, 7 } do
		for _, x in { -5, 2 } do
			add(Vector3.new(0.7, 9, 0.7), stall + Vector3.new(x, 5, z), WOOD, Enum.Material.Wood)
		end
	end
	for stripe = -3, 3 do
		add(Vector3.new(9, 0.4, 2.1), stall + Vector3.new(-1.5, 9.7, stripe * 2.1),
			if stripe % 2 == 0 then CLOTH else STONE, Enum.Material.Fabric)
	end
	local goods = {
		{ Vector3.new(1.3, 1.3, 1.3), AMBER, Enum.PartType.Ball },           -- flare
		{ Vector3.new(0.8, 1.5, 0.8), Color3.fromRGB(140, 180, 170) },      -- tonic
		{ Vector3.new(1.4, 0.5, 1.4), Color3.fromRGB(150, 150, 142) },      -- ward
		{ Vector3.new(1, 1.2, 1), Color3.fromRGB(196, 160, 112) },          -- battery
	}
	for i, item in goods do
		local p = add(item[1], stall + Vector3.new(0, 4.2, -6.5 + i * 2.6), item[2], Enum.Material.Neon)
		if item[3] then p.Shape = item[3] end
	end
	for _, z in { -4, 5 } do
		add(Vector3.new(3, 3, 3), stall + Vector3.new(-4, 2, z), WOOD, Enum.Material.WoodPlanks)
	end
	sign(counter, "SUPPLY STALL", 9)

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "Shop"
	prompt.ActionText = "Browse supplies"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = counter

	-- Training camp: a cloth shelter on four posts, open on every side.
	local camp = Lobby.Camp
	for _, x in { 4, 14 } do
		for _, z in { -10, 10 } do
			add(Vector3.new(0.7, 9, 0.7), camp + Vector3.new(x, 5, z), WOOD, Enum.Material.Wood)
		end
	end
	local canopy = add(Vector3.new(12, 0.4, 22), camp + Vector3.new(9, 9.7, 0), CLOTH, Enum.Material.Fabric)
	sign(canopy, "TRAINING CAMP", 3)

	-- One table for each crew role.
	local rolePrompts = {}
	for i, role in Roles.List do
		local stand = add(Vector3.new(3, 2.6, 3), camp + Vector3.new(9, 1.8, (i - 2) * 7), WOOD, Enum.Material.WoodPlanks)
		-- Sized in studs, so neighbouring signs never overlap.
		sign(stand, `{role.name:upper()}\n{role.about}`, 3.4, UDim2.fromScale(6.4, 1.9))
		local pick = Instance.new("ProximityPrompt")
		pick.Name = "Role"
		pick.ObjectText = role.name
		pick.ActionText = "Take or give back"
		pick.HoldDuration = 0
		pick.MaxActivationDistance = 7
		pick.RequiresLineOfSight = false
		pick.Parent = stand
		rolePrompts[role.key] = pick
	end

	-- Practice course north of the camp, in the shapes you meet in the maze.
	-- Nothing is over 3 tall, so every piece can be jumped.
	local course = camp + Vector3.new(9, 0.5, 0)
	local function block(size, z)
		return add(size, course + Vector3.new(0, size.Y / 2, z), STONE, Enum.Material.Slate)
	end
	sign(block(Vector3.new(9, 1.8, 1.2), 17), "PRACTICE COURSE", 5)
	block(Vector3.new(9, 2.6, 1.2), 24)
	block(Vector3.new(5, 1.5, 3), 31)
	block(Vector3.new(5, 3, 3), 36)
	block(Vector3.new(5, 1.5, 3), 41)

	-- A sign beside each monster on show, on the side nearest the middle.
	for index, words in Lobby.MonsterTips do
		local post = add(Vector3.new(0.6, 4, 0.6), Vector3.new(({ -20, 20, 7 })[index], 2.5, -36), WOOD, Enum.Material.Wood)
		sign(post, words, 4, UDim2.fromOffset(260, 72))
	end
	return rolePrompts
end

return Lobby

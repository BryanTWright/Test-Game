-- "Scan lights the walls". The world is painted with real stone, wood and metal on this
-- player's screen only. With no light it is still pitch black; the scanner carries the light.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Palette = require(ReplicatedStorage.Shared.Palette)
local SculptRay = require(ReplicatedStorage.Shared.SculptRay)
local StillerModel = require(ReplicatedStorage.Shared.StillerModel)

local Reveal = {}

local MATERIALS = {
	wall = "Cobblestone", wall1 = "Cobblestone", wall2 = "Slate", wall3 = "Brick", wall4 = "Granite",
	floor = "Slate", ceiling = "Rock", hedge = "LeafyGrass", crate = "WoodPlanks", board = "WoodPlanks",
	sludge = "Mud", power = "DiamondPlate", exit = "Metal", hide = "Fabric", vault = "CorrodedMetal",
	art = "Marble", relic = "Marble", chime = "Metal", crack = "Basalt",
}
local FADE = 1.2 -- seconds for the light to die after you stop scanning
local RANGE = 55 -- a monster this close and in front of you gets lit

local function paint(part)
	if not part:IsA("BasePart") or part.Material == Enum.Material.Neon then return end
	local kind = part:GetAttribute("ScanKind")
	local material = kind and MATERIALS[kind]
	local colour = part.Color
	-- Only the black building blocks. Anything with a colour of its own keeps it.
	if not material or colour.R + colour.G + colour.B > 0.05 then return end
	part.Material = Enum.Material[material]
	part.Color = Palette.Colors[kind]:Lerp(Color3.new(1, 1, 1), 0.15)
end

local function lamp(class, parent, range, colour)
	local light = Instance.new(class)
	light.Range, light.Color, light.Brightness = range, colour, 0
	light.Parent = parent
	return light
end

local function holder()
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Transparency = 1
	p.Size = Vector3.new(0.2, 0.2, 0.2)
	return p
end

-- A solid Shroud, only ever on this screen, shown while the real one is lit.
local function statue(data)
	local model = Instance.new("Model")
	local centre = holder()
	centre.Parent = model
	model.PrimaryPart = centre
	task.spawn(function()
		local triangles = SculptRay.decode(data)
		-- Built a little at a time, so joining does not stall.
		for i = 1, #triangles, 150 do
			StillerModel.solid(model, table.move(triangles, i, math.min(i + 149, #triangles), 1, {}))
			task.wait()
		end
	end)
	return model
end

-- Returns an object with flash() and step(dt, scanning, inMaze).
function Reveal.new(camera)
	for _, thing in workspace:GetDescendants() do paint(thing) end
	workspace.DescendantAdded:Connect(paint)

	local torch = holder()
	torch.Parent = camera
	local beam = lamp("SpotLight", torch, 60, Color3.fromRGB(214, 230, 255))
	beam.Angle, beam.Face, beam.Shadows = 75, Enum.NormalId.Front, true
	local halo = lamp("PointLight", torch, 30, Color3.fromRGB(190, 205, 235))
	halo.Shadows = true
	local red = holder()
	red.Parent = camera
	local glow = lamp("PointLight", red, 12, Color3.fromRGB(255, 30, 15))

	local statues = {
		statue = statue(require(ReplicatedStorage.Shared.ShroudStill)),
		stiller = statue(require(ReplicatedStorage.Shared.ShroudLobby)),
	}
	local power, burst = 0, 0

	-- The nearest monster in front of you that no wall hides.
	local function seen()
		local from, look = camera.CFrame.Position, camera.CFrame.LookVector
		local folder = workspace:FindFirstChild("Creatures")
		local best, nearest = nil, RANGE
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		for _, model in (if folder then folder:GetChildren() else {}) do
			local torso = model:IsA("Model") and model.PrimaryPart
			if not torso then continue end
			local to = torso.Position - from
			if to.Magnitude >= nearest or to.Unit:Dot(look) < 0.55 then continue end
			params.FilterDescendantsInstances = { model, camera, Players.LocalPlayer.Character }
			if workspace:Raycast(from, to, params) then continue end
			best, nearest = model, to.Magnitude
		end
		return best
	end

	return {
		flash = function() burst = 1 end,
		step = function(dt, scanning, inMaze)
			power = if scanning then 1 else math.max(0, power - dt / FADE)
			burst = math.max(0, burst - dt / FADE)
			if not inMaze then power, burst = 0, 0 end
			torch.CFrame = camera.CFrame
			beam.Brightness = 3 * power
			halo.Brightness = 0.35 * power + 2.5 * burst

			local lit = if power > 0 or burst > 0 then seen() else nil
			local torso = lit and lit.PrimaryPart
			local shape = torso and lit:GetAttribute("Sculpt") and statues[torso:GetAttribute("ScanKind")]
			for _, model in statues do
				if model ~= shape then model.Parent = nil end
			end
			if shape then
				-- Moving thousands of pieces is slow, so only when the monster has moved.
				if shape.PrimaryPart.CFrame ~= torso.CFrame then shape:PivotTo(torso.CFrame) end
				shape.Parent = camera
			end
			glow.Brightness = if torso then 2.5 * math.max(power, burst) else 0
			if torso then red.CFrame = torso.CFrame * CFrame.new(0, 1, -3) end
		end,
	}
end

return Reveal

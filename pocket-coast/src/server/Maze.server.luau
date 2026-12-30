-- Maze: Maze generation utilities

local Maze = {}

function Maze.createWall(x, z, width, depth, color)
	local wall = Instance.new("Part")
	wall.Name = "Wall"
	wall.Anchored = true
	wall.CanCollide = true
	wall.Size = Vector3.new(width, 3, depth)
	wall.CFrame = CFrame.new(x + width / 2, 2, z + depth / 2)
	wall.Color = color
	wall.Material = Enum.Material.Concrete
	wall.Parent = workspace
	return wall
end

function Maze.createDecoration(x, z, type, color)
	local deco = Instance.new("Part")
	deco.Name = "Decoration"
	deco.Anchored = true
	deco.CanCollide = false
	deco.Size = Vector3.new(1, 1, 1)
	deco.CFrame = CFrame.new(x + 0.5, 1.5, z + 0.5)
	deco.Color = color
	deco.Transparency = 0.3
	deco.Parent = workspace
	return deco
end

return Maze

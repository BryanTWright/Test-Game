-- Layout: Maze layout generation

local Layout = {}

function Layout.generate(width, depth)
	local walls = {}
	
	-- Create outer walls
	table.insert(walls, {x = 0, z = 0, width = width, depth = 1}) -- North
	table.insert(walls, {x = 0, z = depth - 1, width = width, depth = 1}) -- South
	table.insert(walls, {x = 0, z = 0, width = 1, depth = depth}) -- West
	table.insert(walls, {x = width - 1, z = 0, width = 1, depth = depth}) -- East
	
	-- Create random internal walls
	local numWalls = math.floor((width * depth) / 25)
	for i = 1, numWalls do
		local wallWidth = math.random(1, math.min(4, width - 2))
		local wallDepth = math.random(1, math.min(4, depth - 2))
		local x = math.random(2, width - wallWidth - 1)
		local z = math.random(2, depth - wallDepth - 1)
		
		-- Don't place in start or exit zones
		if x > 5 or x + wallWidth < width - 5 then
			table.insert(walls, {x = x, z = z, width = wallWidth, depth = wallDepth})
		end
	end
	
	return {
		width = width,
		depth = depth,
		walls = walls,
	}
end

return Layout

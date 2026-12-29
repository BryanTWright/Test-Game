local Maze = require("../src/shared/Maze")

local seed = 12345
local function pick(k)
	seed = (seed * 1103515245 + 12345) % 2147483648
	return math.floor(seed / 65536) % k + 1
end

for _ = 1, 500 do
	local n = 9
	local maze = Maze.generate(n, pick, 14)
	local dist = Maze.distances(maze, 1)
	for i = 1, n * n do
		assert(dist[i], "a room cannot be reached")
		for other in maze.open[i] do
			assert(maze.open[other][i], "a door only opens one way")
		end
	end
	local here, steps = n * n, 0
	while here ~= 1 do
		local nextCell = Maze.nextStep(maze, here, 1)
		assert(maze.open[here][nextCell], "a Stiller would walk through a wall")
		here, steps = nextCell, steps + 1
	end
	assert(steps == dist[n * n], "path is not the shortest")
end
print("maze tests passed: 500 mazes")

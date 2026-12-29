-- Plain maze logic with no Roblox objects, so it can be tested by itself.
local Maze = {}

function Maze.index(n, x, y)
	return (y - 1) * n + x
end

function Maze.coords(n, i)
	return (i - 1) % n + 1, math.floor((i - 1) / n) + 1
end

local function adjacent(n, i)
	local x, y = Maze.coords(n, i)
	local out = {}
	if x > 1 then table.insert(out, i - 1) end
	if x < n then table.insert(out, i + 1) end
	if y > 1 then table.insert(out, i - n) end
	if y < n then table.insert(out, i + n) end
	return out
end

local function link(maze, a, b)
	maze.open[a][b] = true
	maze.open[b][a] = true
end

-- pick(k) must return a whole number from 1 to k.
function Maze.generate(n, pick, extra)
	local maze = { n = n, open = {}, cache = {} }
	for i = 1, n * n do maze.open[i] = {} end

	local visited = { [1] = true }
	local stack = { 1 }
	while #stack > 0 do
		local here = stack[#stack]
		local choices = {}
		for _, other in adjacent(n, here) do
			if not visited[other] then table.insert(choices, other) end
		end
		if #choices == 0 then
			table.remove(stack)
		else
			local nextCell = choices[pick(#choices)]
			link(maze, here, nextCell)
			visited[nextCell] = true
			table.insert(stack, nextCell)
		end
	end

	local closed = {}
	for i = 1, n * n do
		for _, other in adjacent(n, i) do
			if other > i and not maze.open[i][other] then table.insert(closed, { i, other }) end
		end
	end
	for _ = 1, math.min(extra, #closed) do
		local wall = table.remove(closed, pick(#closed))
		link(maze, wall[1], wall[2])
	end
	return maze
end

-- Steps from every room to the goal room.
function Maze.distances(maze, goal)
	if maze.cache[goal] then return maze.cache[goal] end
	local dist = { [goal] = 0 }
	local queue = { goal }
	local head = 1
	while head <= #queue do
		local here = queue[head]
		head += 1
		for other in maze.open[here] do
			if not dist[other] then
				dist[other] = dist[here] + 1
				table.insert(queue, other)
			end
		end
	end
	maze.cache[goal] = dist
	return dist
end

function Maze.nextStep(maze, from, goal)
	if from == goal then return goal end
	local dist = Maze.distances(maze, goal)
	for other in maze.open[from] do
		if dist[other] == dist[from] - 1 then return other end
	end
	return from
end

return Maze

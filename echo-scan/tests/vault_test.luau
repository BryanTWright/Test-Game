local Maze = require("../src/shared/Maze")
local Vault = require("../src/shared/Vault")
local Config = require("../src/shared/Config")

local function pick(k) return math.random(1, k) end
local n, without = Config.GridSize, 0
for _ = 1, 300 do
	local maze = Maze.generate(n, pick, Config.ExtraOpenings)
	local ends = Vault.deadEnds(maze)
	if #ends == 0 then without += 1 end
	for _, e in ends do
		assert(e.room ~= 1 and e.room ~= n * n, "never the start or exit room")
		assert(maze.open[e.room][e.door], "the door must be a way in")
	end
	-- Seal one, then walk the maze: every other room can still be reached.
	local sealed = ends[1]
	if sealed then
		local seen, queue, count = { [1] = true }, { 1 }, 1
		while #queue > 0 do
			local here = table.remove(queue)
			for other in maze.open[here] do
				if other ~= sealed.room and not seen[other] then
					seen[other] = true
					count += 1
					table.insert(queue, other)
				end
			end
		end
		assert(count == n * n - 1, "sealing the vault cut off part of the maze")
	end
end
assert(without < 15, "nearly every maze should have room for a vault")
assert(Vault.line(2, 5):find("2 of 5", 1, true) and not Vault.line(5, 5):find("of 5", 1, true))
assert(Config.Modes.Scary.Chimes == 0, "no chimes in Scary")
print("vault tests passed")

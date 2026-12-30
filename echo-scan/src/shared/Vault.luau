-- Echo chimes: ring them all and a sealed vault opens. No Roblox objects, so it can be tested.
local Vault = {}

-- Rooms with a single way in: { room, door }, where door is the only room next to it.
-- Sealing one of these can never cut off another part of the maze.
function Vault.deadEnds(maze)
	local out = {}
	for room = 2, maze.n * maze.n - 1 do
		local ways, door = 0, nil
		for other in maze.open[room] do
			ways += 1
			door = other
		end
		if ways == 1 then table.insert(out, { room = room, door = door }) end
	end
	return out
end

function Vault.line(rung, total)
	if rung < total then return `Chime {rung} of {total}. The echo hangs in the air.` end
	return "All the chimes ring together. Somewhere, a stone door slides open."
end

Vault.Relic = "The First Lantern. Someone flew here long before the Lantern Moth, and left it for you."

return Vault

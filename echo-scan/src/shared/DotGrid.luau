-- Remembers where dots already are, so scanning fills in gaps instead of using dots up.
-- When the limit is reached, the oldest dot is moved. No Roblox objects, so it can be tested.
local DotGrid = {}

function DotGrid.new(spacing, limit, traces)
	return { spacing = spacing, limit = limit, traces = traces or 0, kept = 0, claims = 0, cells = {}, slots = {}, nextSlot = 1 }
end

-- One number for each little cube of space. The half keeps floors and walls off a cube's edge.
local function keyFor(grid, x, y, z)
	local s = grid.spacing
	return math.floor(x / s + 0.5) + 2048 * (math.floor(y / s + 0.5) + 2048 * math.floor(z / s + 0.5))
end

-- Returns the number of the dot to draw here, or nil if this spot is already painted.
-- When the second value is true, leave the old dot with that number where it is (as a
-- trace) and make a new one. About 1 dot in 4 stays behind like this.
-- Each kind is kept apart, so a floor dot never hides the wall beside it.
function DotGrid.claim(grid, x, y, z, kind)
	local cells = grid.cells[kind]
	if not cells then
		cells = {}
		grid.cells[kind] = cells
	end
	local key = keyFor(grid, x, y, z)
	if cells[key] then return nil end

	local slot = grid.nextSlot
	grid.nextSlot = slot % grid.limit + 1
	local old = grid.slots[slot]
	local keep = false
	if old then
		grid.claims += 1
		-- Things that can vanish (the vault door, a cracked floor) never leave a trace.
		if old.key ~= 0 and grid.kept < grid.traces and grid.claims % 4 == 0
			and old.cells ~= grid.cells.vault and old.cells ~= grid.cells.crack then
			keep = true
			grid.kept += 1
			old.cells[old.key] = true -- stays painted, but no longer has a number
		else
			old.cells[old.key] = nil
		end
		old.cells, old.key = cells, key
	else
		grid.slots[slot] = { cells = cells, key = key }
	end
	cells[key] = slot
	return slot, keep
end

-- Forgets every dot of one kind, for when the thing it painted is gone.
-- Returns their numbers, so the caller can remove them.
function DotGrid.forget(grid, kind)
	local out = {}
	for _, slot in grid.cells[kind] or {} do
		if slot == true then continue end
		table.insert(out, slot)
		grid.slots[slot] = { cells = {}, key = 0 }
	end
	grid.cells[kind] = nil
	return out
end

return DotGrid

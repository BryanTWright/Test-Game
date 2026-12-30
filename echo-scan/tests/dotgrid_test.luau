local DotGrid = require("../src/shared/DotGrid")
local Config = require("../src/shared/Config")

-- A painted spot is skipped. A new spot, or another kind, gets a dot.
local g = DotGrid.new(0.7, 100)
assert(DotGrid.claim(g, 5, 0, 5, "floor") == 1)
assert(DotGrid.claim(g, 5.01, 0, 5.01, "floor") == nil, "already painted")
assert(DotGrid.claim(g, 5, 0.00001, 5, "floor") == nil and DotGrid.claim(g, 5, -0.00001, 5, "floor") == nil, "tiny errors do not matter")
assert(DotGrid.claim(g, 5, 0, 5, "wall1") == 2, "a wall by the floor still shows")
assert(DotGrid.claim(g, 6, 0, 5, "floor") == 3)

-- At the limit the oldest dot moves, and its old spot can be painted again.
local small = DotGrid.new(1, 3)
for i = 1, 3 do assert(DotGrid.claim(small, i * 10, 0, 0, "wall") == i) end
assert(DotGrid.claim(small, 40, 0, 0, "wall") == 1, "reuses the oldest")
assert(DotGrid.claim(small, 10, 0, 0, "wall") == 2, "the oldest spot is free again")
assert(DotGrid.claim(small, 30, 0, 0, "wall") == nil, "newer dots are still there")

-- Forgetting one kind frees its spots and leaves the others alone.
local f = DotGrid.new(1, 3)
DotGrid.claim(f, 10, 0, 0, "vault")
DotGrid.claim(f, 20, 0, 0, "wall")
local gone = DotGrid.forget(f, "vault")
assert(#gone == 1 and gone[1] == 1)
assert(DotGrid.claim(f, 20, 0, 0, "wall") == nil)
assert(DotGrid.claim(f, 10, 0, 0, "vault") == 3, "can be painted again")
assert(DotGrid.claim(f, 30, 0, 0, "wall") == 1, "the empty number is used again")
assert(DotGrid.claim(f, 10, 0, 0, "vault") == nil, "reusing it must not erase the newer dot")
assert(#DotGrid.forget(f, "nothing") == 0)

-- Traces: some old dots stay behind, their spots stay painted, and only up to the limit.
local t = DotGrid.new(1, 4, 2)
local kept = 0
for i = 1, 40 do
	local _, keep = DotGrid.claim(t, i * 10, 0, 0, "wall")
	if keep then kept += 1 end
end
assert(kept == 2, "traces stop at their limit")
local painted = 0
for _ in t.cells.wall do painted += 1 end
assert(painted == 4 + 2)
assert(#DotGrid.forget(t, "wall") == 4, "traces have no number to hand back")

-- No two places in the maze may share a number, or parts of the map would go missing.
local far = Config.GridSize * Config.CellSize
for _, spacing in { Config.DotSpacing, Config.PhoneDotSpacing } do
	assert((far + 1) / spacing < 1024 and Config.WallHeight / spacing < 1024, "the maze is too big for the numbering")
	local grid, seen = DotGrid.new(spacing, 1e6), 0
	for x = -1, far, 8 do for y = -4, Config.WallHeight, 4 do for z = -1, far, 8 do
		assert(DotGrid.claim(grid, x, y, z, "wall"), "two places share a number")
		seen += 1
	end end end
	assert(seen > 1000)
end
assert(Config.PhoneDots <= 5000, "phones were fine with 5000; try a real one before raising it")
print("dot grid tests passed")

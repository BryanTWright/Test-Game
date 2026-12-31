local Routes = require("../../src/shared/Routes")

-- Stretches are numbered 1 to 10 like a pyramid: row 1 is {1}, row 2 {2,3},
-- row 3 {4,5,6}, row 4 {7,8,9,10}. Left keeps your place in the row, right moves along one.
local function drive(choices)
	local r = Routes.new()
	local seen = { Routes.stretch(r) }
	for _, c in choices do
		assert(not Routes.done(r))
		Routes.choose(r, c)
		if not Routes.done(r) then table.insert(seen, Routes.stretch(r)) end
	end
	return r, table.concat(seen, ",")
end

local a, path = drive({ "left", "left", "left", "left" })
assert(path == "1,2,4,7" and Routes.done(a) and Routes.ending(a) == 1)
local b, path2 = drive({ "right", "right", "right", "right" })
assert(path2 == "1,3,6,10" and Routes.ending(b) == 5)
local c, path3 = drive({ "right", "left", "right", "left" })
assert(path3 == "1,3,5,9" and Routes.ending(c) == 3)
assert(#Routes.Endings == 5)
for _, e in Routes.Endings do assert(#e.name > 0 and #e.about > 0 and #e.about <= 60) end
print("routes tests passed")

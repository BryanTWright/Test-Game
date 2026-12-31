local Standings = require("../../src/shared/Standings")

local racers = {
	{ name = "Slow", passed = 2, toNext = 50 },
	{ name = "Second", finished = true, time = 90, passed = 4, toNext = 0 },
	{ name = "Close", passed = 2, toNext = 10 },
	{ name = "First", finished = true, time = 80, passed = 4, toNext = 0 },
	{ name = "Ahead", passed = 3, toNext = 900 },
}
local order = Standings.order(racers)
local names = {}
for _, r in order do table.insert(names, r.name) end
assert(table.concat(names, " ") == "First Second Ahead Close Slow")
assert(racers[1].name == "Slow", "leave the given list as it was")
assert(Standings.place(1) == "1st" and Standings.place(2) == "2nd" and Standings.place(3) == "3rd" and Standings.place(8) == "8th")
print("standings tests passed")

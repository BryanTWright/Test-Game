local Objectives = require("../../src/shared/Objectives")

assert(#Objectives.List >= 8)
local ids = {}
for _, g in Objectives.List do
	assert(not ids[g.id] and #g.text > 0 and #g.text <= 45, g.id)
	ids[g.id] = true
	assert(g.kind == "postcards" or g.kind == "time" or g.kind == "drift" or g.kind == "careful")
end
local stats = { postcards = 3, time = 100, drift = 500, hardHits = 1, finished = true }
assert(Objectives.done({ kind = "postcards", target = 3 }, stats))
assert(not Objectives.done({ kind = "drift", target = 501 }, stats))
assert(Objectives.done({ kind = "time", target = 100 }, stats))
assert(Objectives.done({ kind = "careful", target = 1 }, stats))
assert(not Objectives.done({ kind = "careful", target = 0 }, stats))
stats.finished = false
assert(not Objectives.done({ kind = "time", target = 999 }, stats))
assert(not Objectives.done({ kind = "careful", target = 9 }, stats))
print("objectives tests passed")

local Discoveries = require("../src/shared/Discoveries")

local seen = {}
for _, entry in Discoveries.List do
	assert(not seen[entry.name], "two entries share a name")
	seen[entry.name] = true
	assert(#entry.about > 0 and #entry.about < 80, "about too long: " .. entry.name)
	assert(#entry.kinds > 0, "no kinds listed: " .. entry.name)
	-- Check that find works for every kind in this entry
	for _, kind in entry.kinds do
		assert(Discoveries.find(kind) == entry, "find failed for kind: " .. kind)
	end
end

assert(Discoveries.find("nothing") == nil, "find('nothing') should be nil")

print("discoveries tests passed")
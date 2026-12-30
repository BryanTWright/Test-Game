local Messages = require("../src/shared/Messages")

assert(Messages.arrow(1, 0) == "↑" and Messages.arrow(0, 1) == "→")
assert(Messages.arrow(-1, 0) == "↓" and Messages.arrow(0, -1) == "←")
assert(Messages.arrow(1, 1) == "↗" and Messages.arrow(-1, -1) == "↙")
for name, lines in Messages.Lines do
	for _, line in lines do
		assert(utf8.len(line) <= 45, line)
		-- Only someone who can struggle free is told to press anything.
		if name == "held" then assert(not string.find(line, "Space"), line) end
	end
end
assert(Messages.hint("grabbed", false, 0, 4) ~= "" and Messages.status("playing", 1, 4, "") == "Power cells 1/4")
local Layout = require("../src/shared/Layout")
for _, zone in Layout.Zones do
	local tip = Messages.ZoneTips[zone]
	assert(tip and utf8.len(tip) <= 45, zone)
end
print("messages tests passed")

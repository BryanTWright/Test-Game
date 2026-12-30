-- Distress calls: once in a round, a lost explorer calls for help on the radio.
-- Going is always optional. No Roblox objects, so it can be tested by itself.
local Distress = {}

-- place is filled in with the area's name, which players also see on their screen.
Distress.Callers = {
	{ name = "Wren", call = "My lamp went out and I took a wrong turn. I think this is {place}.",
		story = "I drew a map of this place. Every morning, one wall had moved." },
	{ name = "Marlow", call = "I sat down for a rest and lost my crew. I can see signs for {place}.",
		story = "We counted the statues each night. The number was never the same twice." },
	{ name = "Juniper", call = "My boot is stuck and nobody heard me shout. I'm in {place}.",
		story = "The hedges here lean towards music. I hummed to them and they rustled back." },
	{ name = "Tobias", call = "I followed an echo and it wasn't ours. I'm somewhere in {place}.",
		story = "The echoes answer if you are polite. Mine said good evening." },
	{ name = "Pip", call = "I'm fine, just very lost! This looks like {place} to me.",
		story = "I left a biscuit on a crate as a marker. Something left me a button in return." },
}

-- Stage 2 is already all about freeing explorers, so it has no calls.
function Distress.allowed(stageKind)
	return stageKind ~= "explorers"
end

function Distress.line(caller, place)
	return (caller.call:gsub("{place}", place))
end

-- Picks a room that is not blocked, or nil if there is none.
-- pick(k) must return a whole number from 1 to k.
function Distress.choose(rooms, blocked, pick)
	local open = {}
	for _, room in rooms do
		if not blocked(room) then table.insert(open, room) end
	end
	if #open == 0 then return nil end
	return open[pick(#open)]
end

-- How strong the radio signal is, from the number of rooms still to walk.
function Distress.signal(steps)
	if steps <= 2 then return "strong" end
	if steps <= 6 then return "good" end
	if steps <= 12 then return "weak" end
	return "faint"
end

return Distress

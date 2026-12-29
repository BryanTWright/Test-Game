-- The story and its rules. No Roblox objects, so it can be tested by itself.
-- Your crew flies the Lantern Moth to a dark world to bring a lost survey team
-- home, then has to get off the planet again.
local Stages = {}

Stages.List = {
	{ name = "Landfall", kind = "cells", needed = 4,
		objective = "Collect power cells, then reach the gate" },
	{ name = "The Lost Survey Team", kind = "explorers", needed = 3,
		objective = "Free the trapped explorers, then reach the gate" },
	{ name = "Lift Off", kind = "beacons", needed = 3,
		objective = "Light the beacons, then run for the ship" },
}

-- Returns the stage to play next and whether the crew just escaped the planet.
function Stages.after(index, won)
	if not won then return index, false end
	if index >= #Stages.List then return 1, true end
	return index + 1, false
end

function Stages.crewSize(chosen, players, max)
	return math.clamp(chosen or players, 1, max)
end

function Stages.ready(aboard, size)
	return aboard > 0 and aboard >= size
end

return Stages

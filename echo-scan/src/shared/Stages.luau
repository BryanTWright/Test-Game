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

-- How long the crew gets to reach the ship. steps is how many rooms away the furthest one is.
function Stages.escapeSeconds(steps, least, perRoom)
	return math.max(least, math.ceil(steps * perRoom))
end

function Stages.crewSize(chosen, max)
	return math.clamp(chosen or max, 1, max)
end

-- The countdown starts when the captain is ready, or after `wait` seconds.
function Stages.startCountdown(ready, waited, wait)
	return ready or waited >= wait
end

return Stages

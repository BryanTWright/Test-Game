-- Running energy, from 0 (empty) to 1 (full). No Roblox objects, so it can be tested.
local Stamina = {}

Stamina.RunSeconds = 5    -- a full meter lasts this long
Stamina.RestSeconds = 8   -- time to fill from empty
Stamina.Recover = 0.3     -- after running out, wait for this much

function Stamina.new()
	return { energy = 1, tired = false }
end

-- Moves the meter forward and returns true if the player is running.
function Stamina.step(s, wantsToRun, moving, dt)
	local running = wantsToRun and moving and not s.tired and s.energy > 0
	if running then
		s.energy = math.max(0, s.energy - dt / Stamina.RunSeconds)
		if s.energy == 0 then s.tired = true end
	else
		s.energy = math.min(1, s.energy + dt / Stamina.RestSeconds)
		if s.energy >= Stamina.Recover then s.tired = false end
	end
	return running
end

return Stamina

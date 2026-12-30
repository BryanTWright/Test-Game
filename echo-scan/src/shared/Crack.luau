-- A floor patch that breaks if someone stands on it too long. No Roblox objects, so it can be tested.
local Crack = {}

function Crack.new()
	return { stood = 0, warned = false, broken = false }
end

-- Returns "warn" once when it starts to go, "break" once when it breaks, otherwise nil.
-- Stepping off lets it settle again.
function Crack.step(patch, standing, dt, seconds)
	if patch.broken then return nil end
	if not standing then
		patch.stood = math.max(0, patch.stood - dt)
		if patch.stood == 0 then patch.warned = false end
		return nil
	end
	patch.stood += dt
	if patch.stood >= seconds then
		patch.broken = true
		return "break"
	elseif not patch.warned and patch.stood >= seconds / 3 then
		patch.warned = true
		return "warn"
	end
	return nil
end

return Crack

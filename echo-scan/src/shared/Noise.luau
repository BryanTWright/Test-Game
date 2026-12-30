-- Scanning makes noise. Each player has a meter from 0 (silent) to 1 (heard).
-- No Roblox objects, so it can be tested. loud comes from the version being played.
local Noise = {}

function Noise.new()
	return { level = 0 }
end

-- Moves the meter on. Returns true at the moment something hears you.
function Noise.step(n, scanning, dt, loud, rules)
	if loud <= 0 then
		n.level = 0
		return false
	end
	if scanning then
		n.level += dt * loud / rules.FillSeconds
	else
		n.level = math.max(0, n.level - dt / rules.QuietSeconds)
	end
	if n.level < 1 then return false end
	n.level = rules.After
	return true
end

-- One wide sweep. It can fill the meter, and the next step then reports it.
function Noise.sweep(n, loud, rules)
	if loud > 0 then n.level = math.min(1.05, n.level + rules.Sweep * loud) end
end

return Noise

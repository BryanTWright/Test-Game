-- The countdown for a stretch: reach each checkpoint in order, in time,
-- before the clock runs out. No Roblox objects, so it can be tested by itself.
local Checkpoints = {}

function Checkpoints.new(seconds, count)
	return { left = seconds, total = 0, passed = 0, count = count, over = false, finished = false }
end

-- Count down. The clock stops once the run is over or finished.
function Checkpoints.tick(c, dt)
	if c.over or c.finished then return end
	c.total += dt
	c.left -= dt
	if c.left <= 0 then
		c.left, c.over = 0, true
	end
end

-- Reach checkpoint number. Only the next one, and only while time remains.
-- Returns whether it counted, and adds bonus seconds when it does.
function Checkpoints.reach(c, number, bonus)
	if c.over or c.finished or number ~= c.passed + 1 then return false end
	c.passed += 1
	c.left += bonus
	if c.passed >= c.count then c.finished = true end
	return true
end

return Checkpoints

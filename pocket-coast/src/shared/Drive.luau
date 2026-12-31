-- How the car moves. No Roblox objects, so it can be tested by itself.
-- heading is a turn about the up axis in radians, matching CFrame.Angles(0, heading, 0).
local Drive = {}

-- Every number that changes how driving feels is here.
Drive.Feel = {
	TopSpeed = 90,      -- studs a second
	BoostSpeed = 125,
	Accel = 55,
	Brake = 120,
	Reverse = 25,
	Coast = 18,         -- slowing when you let go
	Turn = 2.1,         -- radians a second
	DriftTurn = 2.9,
	Grip = 12,          -- how fast the car stops sliding; lower is more slippery
	DriftGrip = 4,
	ChargeSeconds = 1.6, -- drifting this long fills the boost
	MinCharge = 0.3,     -- less than this gives nothing
	BoostSeconds = 1.6,  -- length of a full boost
	SandSpeed = 45,      -- top speed off the road
}

function Drive.new(x, z, heading)
	return { x = x, z = z, heading = heading, vx = 0, vz = 0, charge = 0, boost = 0, drifting = false }
end

-- Forward and right for a heading.
function Drive.axes(heading)
	local s, c = math.sin(heading), math.cos(heading)
	return -s, -c, c, -s
end

local function toward(value, target, step)
	if value < target then return math.min(value + step, target) end
	return math.max(value - step, target)
end

-- input: throttle -1..1 (negative brakes, then reverses), steer -1..1 (positive is right),
-- drift true or false.
function Drive.step(car, input, dt, onSand)
	local f = Drive.Feel
	-- Speed and the way the car is travelling, which may not be where it points.
	local fx, fz = Drive.axes(car.heading)
	local forward, move = Drive.speed(car), car.heading
	if forward > 0.01 then
		if car.vx * fx + car.vz * fz < 0 then forward = -forward end
		move = math.atan2(-car.vx / forward, -car.vz / forward)
	end

	local drifting = input.drift and math.abs(input.steer) > 0.2 and forward > 35
	if drifting then
		car.charge = math.min(1, car.charge + dt / f.ChargeSeconds)
	elseif car.charge > 0 then
		if car.charge >= f.MinCharge then car.boost = car.charge * f.BoostSeconds end
		car.charge = 0
	end
	car.drifting = drifting

	local boosting = car.boost > 0
	car.boost = math.max(0, car.boost - dt)
	local top = if boosting then f.BoostSpeed elseif onSand then f.SandSpeed else f.TopSpeed

	if boosting then
		forward = toward(forward, top, f.Accel * 2.5 * dt)
	elseif input.throttle > 0 then
		-- Above the top speed (after a boost, or on sand) it eases back down.
		local rate = if forward > top then f.Coast * 3 else f.Accel * input.throttle
		forward = toward(forward, top, rate * dt)
	elseif input.throttle < 0 then
		if forward > 0 then
			forward = math.max(0, forward - f.Brake * -input.throttle * dt)
		else
			forward = toward(forward, -f.Reverse, f.Accel * 0.6 * dt)
		end
	else
		forward = toward(forward, 0, f.Coast * dt)
	end

	-- No turning on the spot; reversing steers the other way, like a real car.
	local bite = math.clamp(forward / 25, -1, 1)
	car.heading -= input.steer * (if drifting then f.DriftTurn else f.Turn) * bite * dt

	-- The travel direction chases the nose: quickly with grip, lazily in a drift.
	local slip = (car.heading - move + math.pi) % (2 * math.pi) - math.pi
	move += slip * (1 - math.exp(-(if drifting then f.DriftGrip else f.Grip) * (f.GripScale or 1) * dt))
	local mx, mz = Drive.axes(move)
	car.vx, car.vz = mx * forward, mz * forward
	car.x += car.vx * dt
	car.z += car.vz * dt
end

function Drive.speed(car)
	return math.sqrt(car.vx * car.vx + car.vz * car.vz)
end

return Drive

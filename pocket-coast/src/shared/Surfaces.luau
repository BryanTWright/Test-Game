-- How fast a car goes on each surface, from its top speed and off-road
-- share. No Roblox objects, so it can be tested by itself.
local Surfaces = {}

function Surfaces.speed(car, surface)
	if surface == "road" then
		return car.top
	elseif surface == "sand" then
		return car.top * car.offroad
	elseif surface == "dirt" then
		-- Half way between the sand speed and full speed.
		return car.top * (car.offroad + 1) / 2
	elseif surface == "rough" then
		-- Trucks and semis take rough ground as well as sand; the rest
		-- keep only half their sand speed.
		if car.kind == "baja" or car.kind == "semi" then
			return car.top * car.offroad
		end
		return car.top * car.offroad / 2
	end
	return car.top
end

return Surfaces

-- The ten vehicles of stage 3, in lobby order. Each has its own top speed,
-- acceleration, braking, turning, grip, off-road share of top speed, weight,
-- boost charge time (seconds to fill, so lower fills faster) and boost
-- strength. No Roblox objects, so it can be tested by itself.
local Cars = {}

Cars.List = {
	{ id = "pepper-hatch", name = "Pepper Hatch", kind = "street", top = 85, accel = 80, brake = 120, turn = 2.6, grip = 12, offroad = 0.45, weight = 1.5, charge = 1.6, boost = 1.3 },
	{ id = "midnight-tuner", name = "Midnight Tuner", kind = "street", top = 95, accel = 65, brake = 130, turn = 2.4, grip = 14, offroad = 0.4, weight = 2, charge = 0.8, boost = 1.6 },
	{ id = "dune-hopper", name = "Dune Hopper", kind = "baja", top = 90, accel = 55, brake = 100, turn = 2.0, grip = 10, offroad = 1, weight = 3, charge = 1.4, boost = 1.4 },
	{ id = "canyon-crawler", name = "Canyon Crawler", kind = "baja", top = 80, accel = 50, brake = 110, turn = 2.2, grip = 11, offroad = 0.95, weight = 3.5, charge = 1.5, boost = 1.3 },
	{ id = "solstice", name = "Solstice", kind = "exotic", top = 120, accel = 60, brake = 90, turn = 1.6, grip = 9, offroad = 0.35, weight = 2.5, charge = 1.8, boost = 1.5 },
	{ id = "comet", name = "Comet", kind = "exotic", top = 105, accel = 55, brake = 95, turn = 1.7, grip = 10, offroad = 0.4, weight = 2.2, charge = 1.7, boost = 2.4 },
	{ id = "apex-gt", name = "Apex GT", kind = "gt", top = 100, accel = 58, brake = 140, turn = 2.5, grip = 18, offroad = 0.5, weight = 2.8, charge = 1.5, boost = 1.6 },
	{ id = "longhaul-gt", name = "Longhaul GT", kind = "gt", top = 95, accel = 52, brake = 125, turn = 2.1, grip = 13, offroad = 0.6, weight = 3.2, charge = 1.6, boost = 1.5 },
	{ id = "big-mule", name = "Big Mule", kind = "semi", top = 70, accel = 35, brake = 90, turn = 1.4, grip = 8, offroad = 0.85, weight = 8, charge = 2.0, boost = 1.2 },
	{ id = "night-hauler", name = "Night Hauler", kind = "semi", top = 75, accel = 38, brake = 95, turn = 1.5, grip = 8.5, offroad = 0.8, weight = 6.5, charge = 2.1, boost = 1.3 },
}

function Cars.get(id)
	for _, car in Cars.List do
		if car.id == id then return car end
	end
	return nil
end

return Cars

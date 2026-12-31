-- The two races: the beach pyramid with its forks, and the Arctic Dash, where you change
-- from dog sled to snowmobile to snow truck. No Roblox objects, so it can be tested by itself.
local Routes = require("./Routes")

local Tour = {}

Tour.Arctic = { 11, 12, 13 } -- the Arctic stretches, in order

local VEHICLES = { [11] = "sled", [12] = "snowmobile", [13] = "snowtruck" }

-- What changes in Drive.Feel for each vehicle. Anything not listed stays as it is.
local FEEL = {
	sled = { TopSpeed = 62, BoostSpeed = 88, Accel = 30, Brake = 70, Turn = 2.3, Grip = 11, SandSpeed = 40 },
	snowmobile = { TopSpeed = 100, BoostSpeed = 135, Accel = 62, Turn = 2.4, DriftTurn = 3.1, Grip = 12, SandSpeed = 70 },
	snowtruck = { TopSpeed = 80, BoostSpeed = 105, Accel = 40, Turn = 1.9, Grip = 15, SandSpeed = 55 },
}

function Tour.kind(name)
	return if name == "arctic" then "arctic" else "beach"
end

function Tour.total(kind)
	return if kind == "arctic" then 9 else 12
end

-- The stretch you are on. route is only used on the beach.
function Tour.stretch(kind, route, passed)
	if kind == "arctic" then return Tour.Arctic[math.min(3, passed // 3 + 1)] end
	return Routes.stretch(route)
end

function Tour.done(kind, route, passed)
	if kind == "arctic" then return passed >= Tour.total(kind) end
	return Routes.done(route)
end

-- nil means the ordinary car.
function Tour.vehicle(stretch)
	return VEHICLES[stretch]
end

function Tour.feel(vehicle)
	return FEEL[vehicle] or {}
end

return Tour

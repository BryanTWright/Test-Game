-- Times of day and weather: the numbers that set the look, and how slippery the road gets.
-- No Roblox objects, so it can be tested by itself.
local Conditions = {}

-- clock drives Roblox's sky (stars show at night). light is Lighting.Brightness.
-- body is the sun or moon drawn in the sky: colour, and how high it sits in degrees.
Conditions.Skies = {
	{ id = "day", name = "Sunny day", clock = 13, light = 2.6, ambient = { 140, 140, 160 }, fog = { 190, 215, 240 },
		tint = { 255, 250, 240 }, body = { rgb = { 255, 236, 150 }, up = 17, moon = false }, headlights = false },
	{ id = "sunset", name = "Sunset", clock = 17.6, light = 2, ambient = { 150, 110, 120 }, fog = { 245, 165, 125 },
		tint = { 255, 225, 205 }, body = { rgb = { 255, 140, 60 }, up = 7, moon = false }, headlights = false },
	{ id = "night", name = "Moonlit night", clock = 0, light = 1.2, ambient = { 75, 90, 140 }, fog = { 28, 38, 72 },
		tint = { 205, 215, 255 }, body = { rgb = { 235, 240, 255 }, up = 16, moon = true }, headlights = true },
}

-- fog is where the haze starts and ends, in studs. grip is the share of normal grip.
-- fall is what comes down: nil, "rain" or "snow".
Conditions.Weathers = {
	{ id = "clear", name = "Clear", fog = { 900, 2000 }, cloud = 0.4, grip = 1, shows = true },
	{ id = "cloudy", name = "Cloudy", fog = { 700, 1700 }, cloud = 0.75, grip = 1, shows = true },
	{ id = "rain", name = "Rain", fog = { 350, 1100 }, cloud = 0.9, grip = 0.7, fall = "rain", shows = false },
	{ id = "fog", name = "Sea fog", fog = { 60, 520 }, cloud = 0.6, grip = 0.95, shows = false },
	{ id = "snow", name = "Snow", fog = { 300, 1000 }, cloud = 0.85, grip = 0.6, fall = "snow", shows = false },
}

local function find(list, id)
	for _, entry in list do
		if entry.id == id then return entry end
	end
	return list[1]
end

function Conditions.sky(id)
	return find(Conditions.Skies, id)
end

function Conditions.weather(id)
	return find(Conditions.Weathers, id)
end

-- A sky and weather for a race. Fair weather comes up twice as often. random(n) is 1 to n.
function Conditions.pick(random)
	local bag = { "clear", "clear", "clear", "cloudy", "cloudy", "rain", "fog", "snow" }
	return Conditions.Skies[random(#Conditions.Skies)].id, bag[random(#bag)]
end

return Conditions

-- Looks for your car: 12 paints and 6 trails. One of each is free. Prices are
-- coins won by racing, never Robux. No Roblox objects, so it can be tested
-- by itself.
local Paints = {}

Paints.Colours = {
	{ id = "coast-white", name = "Coast White", kind = "paint", rgb = { 245, 240, 225 }, price = 0 },
	{ id = "sunny-red", name = "Sunny Red", kind = "paint", rgb = { 235, 70, 55 }, price = 40 },
	{ id = "sea-blue", name = "Sea Blue", kind = "paint", rgb = { 45, 110, 180 }, price = 40 },
	{ id = "sand-yellow", name = "Sand Yellow", kind = "paint", rgb = { 240, 195, 70 }, price = 60 },
	{ id = "palm-green", name = "Palm Green", kind = "paint", rgb = { 60, 150, 80 }, price = 60 },
	{ id = "coral-pink", name = "Coral Pink", kind = "paint", rgb = { 245, 130, 160 }, price = 80 },
	{ id = "tide-teal", name = "Tide Teal", kind = "paint", rgb = { 45, 175, 165 }, price = 100 },
	{ id = "dusk-purple", name = "Dusk Purple", kind = "paint", rgb = { 120, 85, 165 }, price = 120 },
	{ id = "shell-orange", name = "Shell Orange", kind = "paint", rgb = { 240, 130, 45 }, price = 140 },
	{ id = "lagoon-mint", name = "Lagoon Mint", kind = "paint", rgb = { 130, 230, 175 }, price = 180 },
	{ id = "night-navy", name = "Night Navy", kind = "paint", rgb = { 25, 40, 80 }, price = 250 },
	{ id = "golden-hour", name = "Golden Hour", kind = "paint", rgb = { 215, 155, 30 }, price = 400 },
}

Paints.Trails = {
	{ id = "plain-white", name = "Plain White", kind = "trail", rgb = { 245, 245, 245 }, price = 0 },
	{ id = "foam", name = "Sea Foam", kind = "trail", rgb = { 170, 240, 235 }, price = 60 },
	{ id = "sunset", name = "Sunset Glow", kind = "trail", rgb = { 255, 140, 60 }, price = 100 },
	{ id = "starlight", name = "Starlight", kind = "trail", rgb = { 220, 210, 255 }, price = 150 },
	{ id = "bubble", name = "Bubble Trail", kind = "trail", rgb = { 140, 200, 255 }, price = 220 },
	{ id = "rainbow", name = "Rainbow", kind = "trail", rgb = { 255, 90, 150 }, price = 500 },
}

return Paints

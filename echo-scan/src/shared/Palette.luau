-- A tinted 1920s silent-film look. Like orthochromatic film, reds read as dark
-- and blues as pale, and everything is washed with a tint.
local rgb = Color3.fromRGB

local Palette = {
	Colors = {
		wall = rgb(105, 125, 135), floor = rgb(70, 78, 82), ceiling = rgb(58, 62, 72),
		wall1 = rgb(110, 132, 145), wall2 = rgb(112, 128, 108), wall3 = rgb(92, 112, 140), wall4 = rgb(132, 120, 132),
		hedge = rgb(84, 100, 82), crate = rgb(140, 122, 96), sludge = rgb(122, 124, 86), board = rgb(160, 142, 112),
		stiller = rgb(225, 238, 245), statue = rgb(168, 158, 136),
		power = rgb(238, 212, 150), exit = rgb(178, 222, 188), friend = rgb(214, 178, 130),
		hide = rgb(176, 136, 206),
		chime = rgb(120, 206, 196), vault = rgb(96, 150, 214), relic = rgb(250, 226, 140),
		crack = rgb(206, 128, 96), claw = rgb(180, 180, 180),
	},
	-- Color-blind friendly palette: same keys as Colors, but using light/dark contrast instead of red/green
	ColorBlindColors = {
		wall = rgb(118, 118, 118), floor = rgb(76, 76, 76), ceiling = rgb(66, 66, 66),
		wall1 = rgb(135, 135, 135), wall2 = rgb(100, 100, 100), wall3 = rgb(80, 80, 80), wall4 = rgb(150, 150, 150),
		hedge = rgb(90, 90, 90), crate = rgb(155, 155, 155), sludge = rgb(130, 130, 130), board = rgb(175, 175, 175),
		stiller = rgb(235, 235, 235), statue = rgb(175, 175, 175),
		power = rgb(245, 245, 200), exit = rgb(200, 240, 200), friend = rgb(220, 200, 160),
		hide = rgb(200, 160, 200),
		chime = rgb(140, 220, 210), vault = rgb(110, 160, 220), relic = rgb(255, 235, 180),
		crack = rgb(220, 150, 120), claw = rgb(200, 200, 200),
	},
	-- Kinds that keep their own colour whatever dot colour you wear, so you can spot them.
	Fixed = { power = true, exit = true, hide = true, chime = true, vault = true, relic = true, crack = true },
	-- Color-blind mode disabled by default
	ColorBlind = false,
	Film = {
		Saturation = -0.7,
		Contrast = 0.22,
		Tint = rgb(232, 224, 205),
		Flicker = 0.025, -- keep small: strong flicker is uncomfortable
	},
}

-- Dot colours sold in the store.
Palette.Skins = {
	moonlit = rgb(170, 200, 235),
	sepia = rgb(196, 160, 112),
}

-- Gives dots a surface: stone courses on walls, flagstones on floors, and film
-- grain over everything. Returns the colour for a dot at this position.
function Palette.shade(colour, kind, position)
	local light = 1 + math.noise(position.X * 0.7, position.Y * 0.7, position.Z * 0.7) * 0.45
	if string.sub(kind, 1, 4) == "wall" then
		local course = math.floor(position.Y / 2)
		local along = position.X + position.Z + (course % 2) * 2
		if position.Y % 2 < 0.2 or along % 4 < 0.2 then light *= 0.45 end
		light *= 0.7 + 0.5 * math.clamp(position.Y / 12, 0, 1)
	elseif kind == "floor" then
		if position.X % 4 < 0.25 or position.Z % 4 < 0.25 then light *= 0.5 end
	end
	light = math.clamp(light, 0.25, 1.35)
	return Color3.new(
		math.min(colour.R * light, 1),
		math.min(colour.G * light, 1),
		math.min(colour.B * light, 1)
	)
end

return Palette

-- A tinted 1920s silent-film look. Like orthochromatic film, reds read as dark
-- and blues as pale, and everything is washed with a tint.
local rgb = Color3.fromRGB

return {
	Colors = {
		wall = rgb(105, 125, 135), floor = rgb(70, 78, 82), ceiling = rgb(58, 62, 72),
		wall1 = rgb(110, 132, 145), wall2 = rgb(112, 128, 108), wall3 = rgb(92, 112, 140), wall4 = rgb(132, 120, 132),
		hedge = rgb(84, 100, 82), crate = rgb(140, 122, 96), sludge = rgb(122, 124, 86), board = rgb(160, 142, 112),
		stiller = rgb(225, 238, 245), statue = rgb(168, 158, 136),
		power = rgb(238, 212, 150), exit = rgb(178, 222, 188), friend = rgb(214, 178, 130),
	},
	Film = {
		Saturation = -0.7,
		Contrast = 0.22,
		Tint = rgb(232, 224, 205),
		Flicker = 0.025, -- keep small: strong flicker is uncomfortable
	},
}

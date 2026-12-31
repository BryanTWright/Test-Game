-- Magic items for the bag: free and found in the game, never only for Robux.
-- No Roblox objects, so it can be tested by itself.
local Magic = {}

Magic.List = {
	{ key = "salt", name = "Moon Salt", about = "Breaks a grab and chills nearby Stillers.",
		start = 1, max = 3, escapes = true, freeze = 3, hide = 0, radius = 10 },
	{ key = "bell", name = "Frost Bell", about = "Freezes Stillers near you for 8 seconds.",
		start = 1, max = 2, escapes = true, freeze = 8, hide = 0, radius = 24 },
	{ key = "cloak", name = "Mist Cloak", about = "Breaks a grab, chills Stillers, then hides you.",
		start = 0, max = 1, escapes = true, freeze = 3, hide = 5, radius = 10 },
}

function Magic.get(key)
	for _, item in Magic.List do
		if item.key == key then return item end
	end
	return nil
end

return Magic

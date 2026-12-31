-- The fork pyramid: four rows of stretches, numbered 1, then 2-3, 4-6 and
-- 7-10. Left keeps your place in the row, right moves along one. No Roblox
-- objects, so it can be tested by itself.
local Routes = {}

Routes.Endings = {
	{ name = "Sunny Shallows", about = "A calm finish on warm, shallow water." },
	{ name = "Gull Rock Rest", about = "Rest by the gulls on a quiet rock." },
	{ name = "The Old Pier", about = "Roll home past the weathered old pier." },
	{ name = "Tidepool Steps", about = "Step carefully through the bright tidepools." },
	{ name = "The Lighthouse", about = "Last light at the top of the lighthouse." },
}

function Routes.new()
	return { row = 1, place = 0, rights = 0 }
end

-- The stretch you are on, counting from 1.
function Routes.stretch(r)
	return r.row * (r.row - 1) // 2 + 1 + r.place
end

function Routes.choose(r, side)
	if Routes.done(r) then return end
	r.row += 1
	if side == "right" then
		r.place += 1
		r.rights += 1
	end
end

function Routes.done(r)
	return r.row > 4
end

-- One more ending for every fork taken to the right.
function Routes.ending(r)
	return r.rights + 1
end

return Routes

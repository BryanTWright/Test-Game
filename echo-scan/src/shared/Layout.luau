-- Zones and obstacle placement. No Roblox objects, so it can be tested by itself.
local Layout = {}

Layout.Zones = { "The Gallery", "The Overgrowth", "The Flooded Vault", "The Workshop" }

function Layout.zone(n, x, y)
	local right = x > n / 2
	local bottom = y > n / 2
	return (if bottom then 3 else 1) + (if right then 1 else 0)
end

-- Obstacles sit in the corners of a room, so the two walkways through the
-- middle stay clear and nobody can be sealed in.
Layout.CornerOffset = 4.6
Layout.MaxObstacle = 3.4

function Layout.corners()
	local o = Layout.CornerOffset
	return { { -o, -o }, { o, -o }, { -o, o }, { o, o } }
end

return Layout

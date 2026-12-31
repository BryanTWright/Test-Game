-- Coins won by racing, and what they buy: paints and trails. Never Robux.
-- No Roblox objects, so it can be tested by itself.
local Garage = {}

local PAYOUTS = { 100, 80, 65, 50, 40, 30, 25, 20 }

function Garage.new(coins)
	return { coins = coins, owned = {}, wearing = {} }
end

-- Coins for a finish: by place when finished, a little when not.
function Garage.earn(g, place, finished)
	local amount = 10
	if finished then
		amount = PAYOUTS[place] or 20
	end
	g.coins += amount
	return amount
end

function Garage.buy(g, item)
	if g.owned[item.id] or g.coins < item.price then return false end
	g.coins -= item.price
	g.owned[item.id] = true
	return true
end

function Garage.equip(g, item)
	if not g.owned[item.id] then return false end
	g.wearing[item.kind] = item.id
	return true
end

return Garage

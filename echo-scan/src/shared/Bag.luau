-- The magic bag: what you start with, what you find, and when an item works.
-- No Roblox objects, so it can be tested by itself.
local Magic = require("./Magic")

local Bag = {}

function Bag.new()
	local bag = { items = {}, lastUse = nil }
	for _, item in Magic.List do
		bag.items[item.key] = item.start
	end
	return bag
end

function Bag.count(bag, key)
	return bag.items[key] or 0
end

-- Pick an item up, up to its maximum.
function Bag.add(bag, key)
	local item = Magic.get(key)
	if not item or Bag.count(bag, key) >= item.max then return false end
	bag.items[key] = Bag.count(bag, key) + 1
	return true
end

-- Use an item. Takes one and returns the item, or nil if it cannot be used:
-- none left, too soon after the last use, grabbed without an escape, or
-- free when only the Frost Bell does anything on its own.
function Bag.use(bag, key, grabbed, now)
	local item = Magic.get(key)
	if not item or Bag.count(bag, key) == 0 then return nil end
	if bag.lastUse and now - bag.lastUse < 1 then return nil end
	if grabbed and not item.escapes then return nil end
	if not grabbed and key ~= "bell" then return nil end
	bag.items[key] = Bag.count(bag, key) - 1
	bag.lastUse = now
	return item
end

return Bag

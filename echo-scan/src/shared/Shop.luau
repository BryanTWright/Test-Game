-- The store's items. Prices are in Robux. To charge for real, create each item in
-- the Roblox Creator Dashboard at the same price and paste its number into `id`.
-- While `id` is 0 it is free to try in Studio and "coming soon" in the real game.
local Shop = {}

Shop.Items = {
	-- Used up (Roblox "developer products")
	{ key = "chalk", kind = "use", price = 5, id = 0, hotkey = "C", perRound = 5,
		name = "Glow Chalk", about = "Leave a glowing mark your team can see." },
	{ key = "cell", kind = "use", price = 10, id = 0, hotkey = "B", perRound = 2,
		name = "Spare Battery", about = "Refill your scanner at once." },
	{ key = "tonic", kind = "use", price = 20, id = 0, hotkey = "T", perRound = 2,
		name = "Swift Tonic", about = "10 seconds of running without tiring." },
	{ key = "flare", kind = "use", price = 25, id = 0, hotkey = "F", perRound = 2,
		name = "Lantern Flare", about = "Throw it. Stillers in its light cannot move." },
	{ key = "ward", kind = "use", price = 40, id = 0, perRound = 1,
		name = "Stone Ward", about = "Breaks one grab by itself, once a round." },
	-- Owned forever (Roblox "game passes")
	{ key = "moonlit", kind = "pass", price = 75, id = 0,
		name = "Moonlit Dots", about = "Silver-blue scanner dots. Looks only." },
	{ key = "sepia", kind = "pass", price = 75, id = 0,
		name = "Sepia Dots", about = "Old-photograph scanner dots. Looks only." },
	{ key = "battery", kind = "pass", price = 150, id = 0,
		name = "Big Battery", about = "Your scanner lasts 50% longer." },
	{ key = "founder", kind = "pass", price = 500, id = 0,
		name = "Expedition Founder Kit", about = "Gilded scanner, both dot colours, Big Battery." },
}

Shop.TonicSeconds = 10
Shop.FlareSeconds = 15
Shop.FlareRadius = 18

function Shop.find(key)
	for _, item in Shop.Items do
		if item.key == key then return item end
	end
	return nil
end

return Shop

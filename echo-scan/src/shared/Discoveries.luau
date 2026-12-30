-- Discoveries list. Data only: the client shows these when you scan things.
local Discoveries = {}

Discoveries.List = {
	{ name = "The Gallery", about = "A long hall of broken stone and dust.", kinds = { "wall1" } },
	{ name = "The Overgrowth", about = "Vines have swallowed these corridors whole.", kinds = { "wall2" } },
	{ name = "The Flooded Vault", about = "Ankle-deep water covers the floor here.", kinds = { "wall3" } },
	{ name = "The Workshop", about = "Old tools still sit on a rusted workbench.", kinds = { "wall4" } },
	{ name = "Hedge", about = "Thorny green walls block every path.", kinds = { "hedge" } },
	{ name = "Crate", about = "Stacked wooden crates, ready to topple.", kinds = { "crate" } },
	{ name = "Sludge", about = "Thick green ooze bubbles up from below.", kinds = { "sludge" } },
	{ name = "Board", about = "A creaky board warns of what lies ahead.", kinds = { "board" } },
	{ name = "Statue", about = "A tall figure watches from the shadows.", kinds = { "statue" } },
	{ name = "Stiller", about = "It stands motionless until you look away.", kinds = { "stiller" } },
	{ name = "Power", about = "A sparking wire hums with leftover energy.", kinds = { "power" } },
	{ name = "Exit", about = "A narrow gap leads back to the surface.", kinds = { "exit" } },
	{ name = "Friend", about = "Someone else is down here with you.", kinds = { "friend" } },
	{ name = "Hide", about = "A dark alcove — a good place to wait.", kinds = { "hide" } },
}

function Discoveries.find(kind)
	for _, entry in Discoveries.List do
		for _, k in entry.kinds do
			if k == kind then return entry end
		end
	end
	return nil
end

return Discoveries
-- Discoveries list. Data only: the client shows these when you scan things.
local Discoveries = {}

Discoveries.List = {
	{ name = "The Gallery", about = "A long hall of broken stone and dust.", kinds = { "wall1" } },
	{ name = "The Overgrowth", about = "Vines have swallowed these corridors whole.", kinds = { "wall2" } },
	{ name = "The Flooded Vault", about = "Ankle-deep water covers the floor here.", kinds = { "wall3" } },
	{ name = "The Workshop", about = "Old tools still sit on a rusted workbench.", kinds = { "wall4" } },
	{ name = "Hedge", about = "Thorny and overgrown, but you can slip past.", kinds = { "hedge" } },
	{ name = "Crate", about = "Stacked wooden crates, ready to topple.", kinds = { "crate" } },
	{ name = "Sludge", about = "Thick green ooze bubbles up from below.", kinds = { "sludge" } },
	{ name = "Creaky Board", about = "A creaky board warns of what lies ahead.", kinds = { "board" } },
	{ name = "Statue", about = "A tall figure watches from the shadows.", kinds = { "statue" } },
	{ name = "Stiller", about = "It stands motionless until you look away.", kinds = { "stiller" } },
	{ name = "Power", about = "Something the crew came here for.", kinds = { "power" } },
	{ name = "Exit", about = "The way out, once the crew's work is done.", kinds = { "exit" } },
	{ name = "Friend", about = "Someone else is down here with you.", kinds = { "friend" } },
	{ name = "Hiding Place", about = "A dark alcove — a good place to wait.", kinds = { "hide" } },
	{ name = "Echo Chime", about = "Ring all of them and something opens.", kinds = { "chime" } },
	{ name = "Vault Door", about = "Sealed tight. It is listening for something.", kinds = { "vault" } },
	{ name = "The First Lantern", about = "Left here by someone who came before you.", kinds = { "relic" } },
	{ name = "Wall Carving", about = "Someone was here, and left a picture.", kinds = { "art" } },
	{ name = "Cracked Floor", about = "Fine to cross. Just do not stop on it.", kinds = { "crack" } },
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

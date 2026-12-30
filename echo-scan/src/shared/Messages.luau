-- On-screen text: a little spooky, always kind. TASKS.md task 1.
local Messages = {}

Messages.Lines = {
	idle = { "Next round starts soon", "The dark is waiting...", "Catch your breath, explorer." },
	struggle = { "Tap Space to struggle free!", "Wriggle loose! Tap Space!", "Quick, tap Space to break away!" },
	held = { "Held! Wait for a teammate.", "Stay brave. A friend can free you.", "Stuck fast! Call for your crew." },
	scan = { "Hold click to scan. Q for a wide sweep.", "Something is out there. Keep scanning.",
		"Your light is your map. Hold click.", "Press Q to sweep the whole room." },
	exit = { "Find the green exit.", "All done! Head for the green glow.", "Run for the gate, and don't look back." },
}

-- What to watch for in each area (Layout.Zones). Keep these true to Main's decorate.
Messages.ZoneTips = {
	["The Gallery"] = "Rubble and low walls. Press Space to jump.",
	["The Overgrowth"] = "Creaky boards are loud. Step around them.",
	["The Flooded Vault"] = "Sludge slows you down. Go round the pools.",
	["The Workshop"] = "Stepping blocks here. Try climbing them.",
}

-- Changes every 6 seconds. Not random: these are asked for every frame.
local function pick(lines)
	return lines[math.floor(os.clock() / 6) % #lines + 1]
end

function Messages.status(phase, cells, needed, result)
	if phase == "playing" then
		return `Power cells {cells}/{needed}`
	end
	return if result ~= "" then result else pick(Messages.Lines.idle)
end

function Messages.hint(status, canStruggle, cells, needed)
	if status == "grabbed" then
		return pick(if canStruggle then Messages.Lines.struggle else Messages.Lines.held)
	elseif status == "free" then
		return pick(if cells >= needed then Messages.Lines.exit else Messages.Lines.scan)
	end
	return "Waiting in the lobby."
end

local ARROWS = { "↑", "↗", "→", "↘", "↓", "↙", "←", "↖" }

-- Which way the goal is from where you are looking. ahead and right say how far it is
-- in front of you and to your right (negative means behind, or to your left).
function Messages.arrow(ahead, right)
	local eighth = math.floor(math.atan2(right, ahead) / (math.pi / 4) + 0.5)
	return ARROWS[eighth % 8 + 1]
end

return Messages

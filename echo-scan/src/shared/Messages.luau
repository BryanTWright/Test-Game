-- On-screen text. Spooky but kid-friendly messages.
local Messages = {}

-- Pick one of 4 messages based on time (changes every 6 seconds)
local function pickIndex()
	return math.floor(os.clock() / 6) % 4
end

-- Status messages (phase == "playing" or result != "" or default)
local statusMessages = {
	"Power cells {cells}/{needed}",
	"Cells: {cells} of {needed}",
	"Gathering energy...",
	"Keep scanning!"
}

-- Result messages (when round ends)
local resultMessages = {
	"Next round starts soon",
	"Get ready...",
	"Prepare to enter...",
	"The maze awakens..."
}

-- Hint messages for grabbed players
local grabbedMessages = {
	"Tap Space to struggle free!",
	"Kick! Tap Space!",
	"Struggle with Space!",
	"Wiggle free with Space!"
}

-- Hint messages for free players with cells needed
local freeMessages = {
	"Hold click to scan. Q for a wide sweep.",
	"Click to scan the room.",
	"Q for a broad scan.",
	"Scan with click or Q."
}

-- Hint messages for free players with all cells (exit message)
local exitMessages = {
	"Find the green exit.",
	"Head for the green light.",
	"Exit this way!",
	"Green means go!"
}

-- Hint messages for lobby
local lobbyMessages = {
	"Waiting in the lobby.",
	"Lobby is safe here.",
	"Rest in the lobby.",
	"Safe in the lobby."
}

-- Zone tip messages
local zoneTips = {
	["The Gallery"] = "Watch your step on the creaky boards.",
	["The Overgrowth"] = "Beware of sludge in this area.",
	["The Flooded Vault"] = "Watch out for beams overhead.",
	["The Workshop"] = "Careful around the pillars."
}

function Messages.zoneTip(zoneName)
	local index = pickIndex()
	local tip = zoneTips[zoneName]
	if tip then
		return tip
	end
	return "Explore carefully."
end

function Messages.status(phase, cells, needed, result)
	local index = pickIndex()
	if phase == "playing" then
		local msg = statusMessages[index + 1]
		return msg:gsub("{cells}", tostring(cells)):gsub("{needed}", tostring(needed))
	elseif result ~= "" then
		local msg = resultMessages[index + 1]
		return msg:gsub("{result}", result)
	else
		local msg = resultMessages[index + 1]
		return msg:gsub("{result}", result)
	end
end

function Messages.hint(status, canStruggle, cells, needed)
	local index = pickIndex()
	if status == "grabbed" then
		local msg = grabbedMessages[index + 1]
		return msg:gsub("{cells}", tostring(cells)):gsub("{needed}", tostring(needed))
	elseif status == "free" then
		if cells >= needed then
			local msg = exitMessages[index + 1]
			return msg:gsub("{cells}", tostring(cells)):gsub("{needed}", tostring(needed))
		end
		local msg = freeMessages[index + 1]
		return msg:gsub("{cells}", tostring(cells)):gsub("{needed}", tostring(needed))
	end
	local msg = lobbyMessages[index + 1]
	return msg:gsub("{cells}", tostring(cells)):gsub("{needed}", tostring(needed))
end

return Messages

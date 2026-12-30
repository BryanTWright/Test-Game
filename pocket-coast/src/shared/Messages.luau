-- Messages: Spooky but kid-friendly messages

local Messages = {}

-- Status messages (run every frame, pick one per situation)
local statusMessages = {
	-- Scanning
	scanning = {
		"Scanning...",
		"Finding traces...",
		"Detecting energy...",
		"Tracking signs...",
	},
	
	-- Success
	success = {
		"Found something!",
		"Trace detected!",
		"Signal found!",
		"Pattern recognized!",
	},
	
	-- Failure
	failure = {
		"Nothing here...",
		"Clear path...",
		"Empty space...",
		"Nothing found...",
	},
	
	-- Low battery
	lowBattery = {
		"Battery low...",
		"Power fading...",
		"Energy depleting...",
		"Need to recharge...",
	},
}

-- Hint messages
local hintMessages = {
	-- Can struggle
	struggle = {
		"Try to pull free...",
		"Struggle to move...",
		"Push against it...",
		"Fight the grip...",
	},
	
	-- Cannot struggle
	noStruggle = {
		"Cannot move...",
		"Trapped in place...",
		"Rooted to the spot...",
		"Frozen in time...",
	},
}

function Messages.status(phase, cells, needed, result)
	local messages = statusMessages[phase] or statusMessages.failure
	local index = math.floor(os.clock() / 6) % #messages + 1
	return messages[index]
end

function Messages.hint(canStruggle, cells, needed)
	if canStruggle then
		local messages = hintMessages.struggle
		local index = math.floor(os.clock() / 6) % #messages + 1
		return messages[index]
	else
		local messages = hintMessages.noStruggle
		local index = math.floor(os.clock() / 6) % #messages + 1
		return messages[index]
	end
end

return Messages

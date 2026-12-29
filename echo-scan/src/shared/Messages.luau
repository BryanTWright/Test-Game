-- On-screen text. Basic version; TASKS.md asks the local model to improve it.
local Messages = {}

function Messages.status(phase, cells, needed, result)
	if phase == "playing" then
		return `Power cells {cells}/{needed}`
	end
	return if result ~= "" then result else "Next round starts soon"
end

function Messages.hint(status, canStruggle, cells, needed)
	if status == "grabbed" then
		return if canStruggle then "Tap Space to struggle free!" else "Held! Wait for a teammate."
	elseif status == "free" then
		if cells >= needed then return "Find the green exit." end
		return "Hold click to scan. Q for a wide sweep."
	end
	return "Waiting in the lobby."
end

return Messages

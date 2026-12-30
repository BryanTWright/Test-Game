local Roles = require("../src/shared/Roles")
local Config = require("../src/shared/Config")

local seen = {}
for _, role in Roles.List do
	assert(not seen[role.key], "two roles share a key")
	seen[role.key] = true
	assert(#role.about > 0 and #role.about <= 60, "description too long for a sign: " .. role.name)
	assert(Roles.find(role.key) == role)
end
assert(#Roles.List == 3 and Roles.find("nobody") == nil)

assert(Roles.find("medic").RescueHold == 2 and Roles.find("medic").RescueHold < Config.RescueHold)
assert(Roles.find("scout").ScanRange == 1.25)
assert(Roles.find("engineer").Recharge == 1.25)

assert(Roles.limit("Explorer") >= Config.MaxCrew, "no limit in Explorer")
assert(Roles.limit("Hybrid") == 2 and Roles.limit("Scary") == 1)
for _, mode in Config.ModeOrder do assert(Roles.limit(mode) >= 1) end
print("roles tests passed")

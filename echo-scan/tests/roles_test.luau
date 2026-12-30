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

-- Handing out roles: first aboard goes first, and no role is always fine.
local function gets(picks, mode) return table.concat(Roles.assign(picks, Roles.limit(mode)), ",") end
assert(gets({ "medic", "medic", "scout" }, "Scary") == "medic,,scout")
assert(gets({ "medic", "medic", "medic" }, "Hybrid") == "medic,medic,")
assert(gets({ "medic", "medic", "medic", "medic", "medic", "medic" }, "Explorer") == "medic,medic,medic,medic,medic,medic")
assert(gets({ "", "", "engineer" }, "Scary") == ",,engineer", "playing without a role is allowed")
assert(gets({ "wizard", "scout" }, "Scary") == ",scout", "made-up roles are ignored")
assert(gets({}, "Scary") == "")

assert(Roles.value("scout", "ScanRange", 1) == 1.25 and Roles.value("medic", "ScanRange", 1) == 1)
assert(Roles.value("", "Recharge", 1) == 1 and Roles.value(nil, "Recharge", 1) == 1)
print("roles tests passed")

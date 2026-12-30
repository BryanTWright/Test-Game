local Stages = require("../src/shared/Stages")

local i, escaped = 1, false
for _ = 1, #Stages.List do i, escaped = Stages.after(i, true) end
assert(i == 1 and escaped, "winning every stage should get you off the planet")
i, escaped = Stages.after(2, false)
assert(i == 2 and not escaped, "losing repeats the stage")
assert(Stages.crewSize(nil, 6) == 6 and Stages.crewSize(3, 6) == 3 and Stages.crewSize(9, 6) == 6)
print("stage tests passed")

assert(not Stages.startCountdown(false, 29, 30) and Stages.startCountdown(true, 1, 30), "ready starts it early")
assert(Stages.startCountdown(false, 30, 30), "30 seconds starts it anyway")
print("launch tests passed")

local Config = require("../src/shared/Config")
local Escape = Config.Escape
assert(Stages.escapeSeconds(3, 60, 3) == 60 and Stages.escapeSeconds(40, 60, 3) == 120)
assert(Escape.PerRoom >= 2 * Config.CellSize / Config.PlayerSpeed, "time to walk it twice over, for wrong turns")
assert(Config.Modes.Explorer.Chase == 0, "nobody can fail the escape in Explorer")
print("escape tests passed")

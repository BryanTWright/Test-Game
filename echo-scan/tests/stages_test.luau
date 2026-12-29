local Stages = require("../src/shared/Stages")

local i, escaped = 1, false
for _ = 1, #Stages.List do i, escaped = Stages.after(i, true) end
assert(i == 1 and escaped, "winning every stage should get you off the planet")
i, escaped = Stages.after(2, false)
assert(i == 2 and not escaped, "losing repeats the stage")
assert(Stages.crewSize(nil, 2, 4) == 2 and Stages.crewSize(3, 1, 4) == 3 and Stages.crewSize(nil, 9, 4) == 4)
assert(not Stages.ready(0, 1) and not Stages.ready(1, 2) and Stages.ready(2, 2))
print("stage tests passed")

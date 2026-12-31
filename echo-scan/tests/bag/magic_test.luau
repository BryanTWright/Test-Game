local Magic = require("../../src/shared/Magic")

assert(#Magic.List == 3)
local salt, bell, cloak = Magic.get("salt"), Magic.get("bell"), Magic.get("cloak")
assert(salt == Magic.List[1] and bell == Magic.List[2] and cloak == Magic.List[3])
assert(Magic.get("sword") == nil)
assert(salt.start == 1 and bell.start == 1 and cloak.start == 0)
assert(salt.max == 3 and bell.max == 2 and cloak.max == 1)
assert(salt.escapes and bell.escapes and cloak.escapes)
assert(salt.freeze == 3 and salt.radius == 10 and bell.freeze == 8 and bell.radius == 24)
assert(cloak.freeze == 3 and cloak.hide == 5 and salt.hide == 0 and bell.hide == 0)
for _, item in Magic.List do assert(#item.name > 0 and #item.about > 0 and #item.about <= 60, item.key) end
print("magic tests passed")

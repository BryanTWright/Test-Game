local Messages = require("../src/shared/Messages")

assert(Messages.arrow(1, 0) == "↑" and Messages.arrow(0, 1) == "→")
assert(Messages.arrow(-1, 0) == "↓" and Messages.arrow(0, -1) == "←")
assert(Messages.arrow(1, 1) == "↗" and Messages.arrow(-1, -1) == "↙")
print("messages tests passed")

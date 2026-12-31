local Format = require("../../src/shared/Format")

assert(Format.clock(0) == "0:00.00" and Format.clock(65.2) == "1:05.20" and Format.clock(600) == "10:00.00")
assert(Format.countdown(12) == "12" and Format.countdown(11.01) == "12" and Format.countdown(0) == "0")
assert(Format.countdown(-3) == "0")
assert(Format.gap(1.25) == "+1.25" and Format.gap(-0.4) == "-0.40" and Format.gap(0) == "+0.00")
print("format tests passed")

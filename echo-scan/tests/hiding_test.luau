local Hiding = require("../src/shared/Hiding")

-- Rooms: never the start or the exit, and always a real corner.
local function pick(k) return math.random(1, k) end
local total = 0
for _ = 1, 200 do
	for room, corner in Hiding.rooms(13, 4, 8, pick) do
		assert(room > 1 and room < 169, "no hiding place in the start or exit room")
		assert(corner >= 1 and corner <= 4, "corner must exist")
		total += 1
	end
end
assert(total / 200 > 14 and total / 200 < 28, "about 1 room in 8")

-- You must scan it first.
local place = Hiding.new()
assert(not Hiding.enter(place, "ann", 0, 10), "cannot use a place you have not scanned")
place.found.ann, place.found.ben = true, true
assert(Hiding.enter(place, "ann", 0, 10), "scanned, so it can be used")

-- One player at a time, for 10 seconds.
assert(not Hiding.enter(place, "ben", 1, 10), "only one player fits")
assert(not Hiding.enter(place, "ann", 1, 10), "hiding again must not reset the time")
assert(Hiding.secondsLeft(place, 0) == 10 and Hiding.secondsLeft(place, 9.5) == 1)
assert(Hiding.secondsLeft(place, 10) == 0, "time runs out")

-- Then the place rests for 15 seconds, for everyone.
Hiding.leave(place, 10, 15)
assert(place.player == nil and Hiding.secondsLeft(place, 10) == 0)
assert(not Hiding.canEnter(place, "ben", 24.9), "still resting")
assert(Hiding.canEnter(place, "ben", 25), "ready again")

-- Leaving an empty place must not restart its rest.
Hiding.leave(place, 100, 15)
assert(Hiding.canEnter(place, "ann", 100))
print("hiding tests passed")

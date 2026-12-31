local Courses = require("../../src/shared/Courses")

assert(#Courses.List == 4)
for _, c in Courses.List do
	assert(#c.name > 0 and Courses.get(c.id) == c and #c.legs >= 1)
	local total = 0
	for i, leg in c.legs do
		assert(leg.kind == "road" or leg.kind == "boat")
		assert(#leg.place > 0 and leg.seconds >= 15 and leg.seconds <= 90, `{c.name} leg {i}`)
		total += leg.seconds
		if leg.kind == "boat" then
			assert(i > 1 and c.legs[i - 1].kind == "road" and c.legs[i + 1] and c.legs[i + 1].kind == "road",
				"a boat crossing runs from road to road")
		end
	end
	assert(total <= 480, `{c.name} is over 8 minutes`)
end
local tour = Courses.get("world-tour")
local boats = 0
for _, leg in tour.legs do if leg.kind == "boat" then boats += 1 end end
assert(tour.legs[2].place == "California" and tour.legs[3].kind == "boat", "drive to California, then sail")
assert(boats == 3 and tour.legs[1].place == "New York" and tour.legs[#tour.legs].place == "Great Wall")
assert(Courses.get("coast-to-coast").legs[1].place == "New York")
assert(Courses.get("beach-forks") and Courses.get("baja-rally"))
print("courses tests passed")

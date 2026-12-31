local Conditions = require("../src/shared/Conditions")

assert(#Conditions.Skies == 3 and #Conditions.Weathers == 5)
assert(Conditions.sky("night").headlights and Conditions.sky("night").body.moon)
assert(not Conditions.sky("day").headlights and not Conditions.sky("day").body.moon)
for _, w in Conditions.Weathers do
	assert(w.grip >= 0.5 and w.grip <= 1, "slippery, never undriveable")
	assert(w.fog[1] < w.fog[2] and w.fog[2] >= 500, "you can always see the next bend")
end
assert(Conditions.weather("nothing").id == "clear")
for n = 1, 8 do
	local sky, weather = Conditions.pick(function(max) return math.min(n, max) end)
	assert(Conditions.sky(sky).id == sky and Conditions.weather(weather).id == weather)
end
print("conditions tests passed")

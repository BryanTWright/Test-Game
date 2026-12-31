-- The four stage 3 courses, each a list of road and boat legs. A leg's
-- seconds is the rough time for that leg. No Roblox objects, so it can be
-- tested by itself.
local Courses = {}

Courses.List = {
	{
		id = "beach-forks", name = "Beach Forks",
		legs = {
			{ kind = "road", place = "Beach Forks", seconds = 45 },
			{ kind = "road", place = "Harbour", seconds = 45 },
		},
	},
	{
		id = "coast-to-coast", name = "Coast to Coast",
		legs = {
			{ kind = "road", place = "New York", seconds = 60 },
			{ kind = "road", place = "The Plains", seconds = 60 },
			{ kind = "road", place = "The Mountains", seconds = 60 },
			{ kind = "road", place = "The Desert", seconds = 60 },
			{ kind = "road", place = "California", seconds = 60 },
		},
	},
	{
		id = "world-tour", name = "Pacific World Tour",
		legs = {
			{ kind = "road", place = "New York", seconds = 70 },
			{ kind = "road", place = "California", seconds = 50 },
			{ kind = "boat", place = "Hawaii", seconds = 60 },
			{ kind = "road", place = "Hawaii", seconds = 40 },
			{ kind = "boat", place = "Japan", seconds = 60 },
			{ kind = "road", place = "Japan", seconds = 50 },
			{ kind = "boat", place = "China", seconds = 60 },
			{ kind = "road", place = "Great Wall", seconds = 50 },
		},
	},
	{
		id = "baja-rally", name = "Baja Rally",
		legs = {
			{ kind = "road", place = "Desert", seconds = 60 },
			{ kind = "road", place = "Dunes", seconds = 60 },
			{ kind = "road", place = "Baja", seconds = 60 },
		},
	},
}

function Courses.get(id)
	for _, course in Courses.List do
		if course.id == id then return course end
	end
	return nil
end

return Courses

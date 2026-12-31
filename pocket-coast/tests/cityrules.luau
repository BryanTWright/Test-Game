-- The checks every city skyline must pass.
local shapes = { block = true, cylinder = true, ball = true, pyramid = true, spire = true }

return function(city, id, landmarks)
	assert(city.id == id and #city.name > 0, "id and name")
	assert(#city.buildings >= 50 and #city.buildings <= 90, `{id}: {#city.buildings} buildings, want 50 to 90`)
	local tiers, named, boxes, colours = 0, {}, {}, {}
	for i, b in city.buildings do
		assert(b.x >= -600 and b.x <= 600 and b.z >= 0 and b.z <= 300, `{id} building {i} is off the map`)
		assert(#b.tiers >= 1, `{id} building {i} has no tiers`)
		local height, w, d = 0, 0, 0
		for _, t in b.tiers do
			tiers += 1
			assert(shapes[t.shape], `{id} building {i}: unknown shape {t.shape}`)
			assert(t.w > 0 and t.h > 0 and t.d > 0 and t.w <= 260 and t.d <= 200, `{id} building {i}: size`)
			assert(#t.rgb == 3)
			for _, v in t.rgb do assert(v >= 0 and v <= 255) end
			colours[table.concat(t.rgb, ",")] = true
			height, w, d = height + t.h, math.max(w, t.w), math.max(d, t.d)
		end
		for j, o in boxes do
			assert(math.abs(b.x - o.x) >= (w + o.w) / 2 or math.abs(b.z - o.z) >= (d + o.d) / 2,
				`{id}: building {i} overlaps building {j}`)
		end
		boxes[i] = { x = b.x, z = b.z, w = w, d = d }
		if b.name then
			assert(not named[b.name], `{id}: two called {b.name}`)
			named[b.name] = height
		end
	end
	assert(tiers <= 250, `{id}: {tiers} tiers, at most 250`)
	for name, metres in landmarks do
		assert(named[name], `{id}: missing {name}`)
		assert(math.abs(named[name] - metres / 2) <= metres / 2 * 0.1,
			`{id}: {name} is {named[name]} studs tall, want about {metres / 2}`)
	end
	-- Laid out like a city, not a chessboard.
	local seen, spread = {}, 0
	for _, box in boxes do
		if not seen[box.x] then
			seen[box.x] = true
			spread += 1
		end
	end
	assert(spread >= 35, `{id}: buildings stand in columns; move them off the grid`)
	-- Nothing tall may stand in front of a landmark (smaller z is nearer the road).
	for i, b in city.buildings do
		if not b.name then continue end
		for j, front in city.buildings do
			if front.z < b.z and math.abs(front.x - b.x) < (boxes[i].w + boxes[j].w) / 2 then
				local h = 0
				for _, t in front.tiers do h += t.h end
				assert(h <= named[b.name] * 0.7, `{id}: building {j} hides {b.name}`)
			end
		end
	end
	local count = 0
	for _ in colours do count += 1 end
	assert(count >= 6, `{id}: use more colours`)
	return named
end

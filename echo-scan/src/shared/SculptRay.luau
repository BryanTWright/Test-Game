-- Finds where a ray hits a sculpted shape, so the scanner can paint its true surface.
-- No Roblox objects, so it can be tested by itself.
local SculptRay = {}

local LEAF = 6 -- triangles in the smallest box

function SculptRay.decode(data)
	local corners, faces = {}, {}
	for number in string.gmatch(data.v, "%-?%d+") do
		table.insert(corners, tonumber(number) / 100)
	end
	for number in string.gmatch(data.f, "%d+") do
		table.insert(faces, tonumber(number))
	end
	local triangles = {}
	for i = 1, #faces, 4 do
		local t = { shade = faces[i + 3] }
		for c = 0, 2 do
			local at = (faces[i + c] - 1) * 3
			t[c * 3 + 1], t[c * 3 + 2], t[c * 3 + 3] = corners[at + 1], corners[at + 2], corners[at + 3]
		end
		table.insert(triangles, t)
	end
	return triangles
end

-- Sorts triangles into boxes inside boxes, so a ray only tests the few near it.
local function box(triangles)
	local node = { math.huge, math.huge, math.huge, -math.huge, -math.huge, -math.huge }
	for _, t in triangles do
		for c = 0, 6, 3 do
			for axis = 1, 3 do
				node[axis] = math.min(node[axis], t[c + axis])
				node[axis + 3] = math.max(node[axis + 3], t[c + axis])
			end
		end
	end
	if #triangles <= LEAF then
		node.triangles = triangles
		return node
	end
	local axis = 1
	for a = 2, 3 do
		if node[a + 3] - node[a] > node[axis + 3] - node[axis] then axis = a end
	end
	table.sort(triangles, function(p, q)
		return p[axis] + p[axis + 3] + p[axis + 6] < q[axis] + q[axis + 3] + q[axis + 6]
	end)
	local half = #triangles // 2
	node.left = box(table.move(triangles, 1, half, 1, {}))
	node.right = box(table.move(triangles, half + 1, #triangles, 1, {}))
	return node
end

function SculptRay.build(data)
	return box(SculptRay.decode(data))
end

local function meets(node, ox, oy, oz, ix, iy, iz, far)
	local ax, bx = (node[1] - ox) * ix, (node[4] - ox) * ix
	local ay, by = (node[2] - oy) * iy, (node[5] - oy) * iy
	local az, bz = (node[3] - oz) * iz, (node[6] - oz) * iz
	local enter = math.max(math.min(ax, bx), math.min(ay, by), math.min(az, bz), 0)
	local leave = math.min(math.max(ax, bx), math.max(ay, by), math.max(az, bz), far)
	return enter <= leave
end

local function triangle(t, ox, oy, oz, dx, dy, dz)
	local ex, ey, ez = t[4] - t[1], t[5] - t[2], t[6] - t[3]
	local fx, fy, fz = t[7] - t[1], t[8] - t[2], t[9] - t[3]
	local px, py, pz = dy * fz - dz * fy, dz * fx - dx * fz, dx * fy - dy * fx
	local det = ex * px + ey * py + ez * pz
	if math.abs(det) < 1e-9 then return nil end
	local sx, sy, sz = ox - t[1], oy - t[2], oz - t[3]
	local u = (sx * px + sy * py + sz * pz) / det
	if u < 0 or u > 1 then return nil end
	local qx, qy, qz = sy * ez - sz * ey, sz * ex - sx * ez, sx * ey - sy * ex
	local v = (dx * qx + dy * qy + dz * qz) / det
	if v < 0 or u + v > 1 then return nil end
	local distance = (fx * qx + fy * qy + fz * qz) / det
	return if distance > 0 then distance else nil
end

-- How brightly a triangle catches a lamp low and to one side, so folds and features show.
local function lit(t, dx, dy, dz)
	local ex, ey, ez = t[4] - t[1], t[5] - t[2], t[6] - t[3]
	local fx, fy, fz = t[7] - t[1], t[8] - t[2], t[9] - t[3]
	local nx, ny, nz = ey * fz - ez * fy, ez * fx - ex * fz, ex * fy - ey * fx
	local length = math.sqrt(nx * nx + ny * ny + nz * nz)
	if length == 0 then return 1 end
	if nx * dx + ny * dy + nz * dz > 0 then length = -length end -- face the viewer
	local toward = (-0.6 * nx - 0.35 * ny - 0.72 * nz) / length
	return 0.3 + 0.95 * math.max(0, toward)
end

-- Returns the distance to the nearest hit, its shade and how brightly it is lit, or nil.
function SculptRay.cast(root, ox, oy, oz, dx, dy, dz)
	local ix = 1 / (if dx == 0 then 1e-9 else dx)
	local iy = 1 / (if dy == 0 then 1e-9 else dy)
	local iz = 1 / (if dz == 0 then 1e-9 else dz)
	local best, shade, found = math.huge, nil, nil
	local stack = { root }
	while #stack > 0 do
		local node = table.remove(stack)
		if not meets(node, ox, oy, oz, ix, iy, iz, best) then continue end
		if node.triangles then
			for _, t in node.triangles do
				local distance = triangle(t, ox, oy, oz, dx, dy, dz)
				if distance and distance < best then best, shade, found = distance, t.shade, t end
			end
		else
			table.insert(stack, node.left)
			table.insert(stack, node.right)
		end
	end
	if found then return best, shade, lit(found, dx, dy, dz) end
	return nil
end

return SculptRay

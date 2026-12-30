local WallArt = require("../src/shared/WallArt")
local Config = require("../src/shared/Config")

assert(WallArt.OneIn >= 1 and #WallArt.Pieces > 0)
for _, piece in WallArt.Pieces do
	for _, box in piece.boxes do
		local along, up, width, height = box[1], box[2], box[3], box[4]
		assert(width > 0 and height > 0, piece.name)
		assert(math.abs(along) + width / 2 <= Config.CellSize / 4 + 0.5, "too wide: " .. piece.name)
		assert(up - height / 2 > 1 and up + height / 2 < Config.WallHeight, "off the wall: " .. piece.name)
	end
end
print("wall art tests passed")

-- Palette: Color definitions for the game

return {
	Colors = {
		-- Basic colors
		white = Color3.fromRGB(255, 255, 255),
		gray = Color3.fromRGB(128, 128, 128),
		black = Color3.fromRGB(0, 0, 0),
		
		-- Primary colors
		red = Color3.fromRGB(255, 80, 80),
		orange = Color3.fromRGB(255, 165, 0),
		yellow = Color3.fromRGB(255, 255, 0),
		green = Color3.fromRGB(0, 255, 0),
		blue = Color3.fromRGB(0, 120, 255),
		purple = Color3.fromRGB(180, 0, 255),
		pink = Color3.fromRGB(255, 105, 180),
		
		-- Scan-specific colors
		stone = Color3.fromRGB(160, 160, 160),
		wood = Color3.fromRGB(139, 90, 45),
		metal = Color3.fromRGB(105, 105, 105),
		energy = Color3.fromRGB(0, 255, 255),
		ghost = Color3.fromRGB(200, 200, 255),
		
		-- Special scan kinds
		claw = Color3.fromRGB(255, 0, 0),
		footprint = Color3.fromRGB(139, 69, 19),
	},
	
	ColorBlind = false,
	
	ColorBlindColors = {
		white = Color3.fromRGB(255, 255, 255),
		gray = Color3.fromRGB(160, 160, 160),
		black = Color3.fromRGB(0, 0, 0),
		red = Color3.fromRGB(255, 160, 160),
		orange = Color3.fromRGB(255, 200, 100),
		yellow = Color3.fromRGB(255, 255, 180),
		green = Color3.fromRGB(160, 255, 160),
		blue = Color3.fromRGB(160, 200, 255),
		purple = Color3.fromRGB(200, 160, 255),
		pink = Color3.fromRGB(255, 180, 220),
		stone = Color3.fromRGB(180, 180, 180),
		wood = Color3.fromRGB(180, 140, 90),
		metal = Color3.fromRGB(160, 160, 160),
		energy = Color3.fromRGB(160, 255, 255),
		ghost = Color3.fromRGB(220, 220, 255),
		claw = Color3.fromRGB(255, 100, 100),
		footprint = Color3.fromRGB(180, 120, 80),
	},
}

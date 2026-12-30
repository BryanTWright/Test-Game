-- Gallery: Decoration creation for The Gallery zone

local Gallery = {}

function Gallery.create()
	-- Create decorative pillars
	for i = 1, 8 do
		local pillar = Instance.new("Part")
		pillar.Name = "Pillar"
		pillar.Anchored = true
		pillar.CanCollide = false
		pillar.Size = Vector3.new(1, 6, 1)
		pillar.CFrame = CFrame.new(10 + i * 5, 3, 10)
		pillar.Color = Color3.fromRGB(200, 200, 200)
		pillar.Material = Enum.Material.Plastic
		pillar.Parent = workspace
	end
	
	-- Create hanging lights
	for i = 1, 6 do
		local light = Instance.new("PointLight")
		light.Name = "GalleryLight"
		light.Brightness = 2
		light.Range = 15
		light.Color = Color3.fromRGB(255, 255, 200)
		light.CFrame = CFrame.new(10 + i * 5, 6, 10)
		light.Parent = workspace
	end
end

return Gallery

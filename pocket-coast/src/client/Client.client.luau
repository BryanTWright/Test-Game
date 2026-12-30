-- Client: Client-side logic

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Load shared modules
local Config = require(ReplicatedStorage.Config)
local Palette = require(ReplicatedStorage.Palette)
local Roles = require(ReplicatedStorage.Roles)

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

-- Game state
local battery = Config.BatteryMax
local scanning = false
local gun = nil
local gunParts = {}

-- Scanner sound
local scannerSound = Instance.new("Sound")
scannerSound.SoundId = "rbxasset://sounds/electronicpingshort.wav"
scannerSound.Volume = 0.5
scannerSound.Looped = false
scannerSound.Parent = player:WaitForChild("Backpack")

-- Scanner light
local scannerLight = Instance.new("PointLight")
scannerLight.Name = "ScannerLight"
scannerLight.Brightness = 2
scannerLight.Range = 15
scannerLight.Color = Color3.fromRGB(0, 255, 255)
scannerLight.Parent = character:WaitForChild("Head")

-- Crewmate lights
local crewmateLights = {}

-- Create gun model
local function createGun()
	local gunModel = Instance.new("Model")
	gunModel.Name = "ScannerGun"
	gunModel.Parent = player:WaitForChild("Backpack")
	
	-- Gun body
	gunParts.body = Instance.new("Part")
	gunParts.body.Name = "Body"
	gunParts.body.Size = Vector3.new(1, 0.5, 3)
	gunParts.body.CFrame = CFrame.new(0, 0, 0)
	gunParts.body.Color = Palette.Colors.gray
	gunParts.body.Material = Enum.Material.Plastic
	gunParts.body.Parent = gunModel
	
	-- Gun handle
	gunParts.handle = Instance.new("Part")
	gunParts.handle.Name = "Handle"
	gunParts.handle.Size = Vector3.new(0.5, 1, 1)
	gunParts.handle.CFrame = CFrame.new(0, -0.75, 1)
	gunParts.handle.Color = Palette.Colors.black
	gunParts.handle.Material = Enum.Material.RoughPlastic
	gunParts.handle.Parent = gunModel
	
	-- Gun lens (scanner light attachment)
	gunParts.lens = Instance.new("Part")
	gunParts.lens.Name = "Lens"
	gunParts.lens.Size = Vector3.new(1, 0.2, 0.5)
	gunParts.lens.CFrame = CFrame.new(0, 0, -1.5)
	gunParts.lens.Color = Palette.Colors.blue
	gunParts.lens.Transparency = 0.3
	gunParts.lens.Parent = gunModel
	
	-- Scanner light attached to lens
	scannerLight.Parent = gunParts.lens
	
	return gunModel
end

-- Update scanner light
local function updateScannerLight()
	if not gun or not gunParts.lens then
		return
	end
	
	-- Position light at lens
	scannerLight.CFrame = gunParts.lens.CFrame
	scannerLight.Brightness = 2 + battery * 3
	scannerLight.Range = 15 + battery * 10
	
	-- Color based on battery
	if battery > 0.5 then
		scannerLight.Color = Color3.fromRGB(0, 255, 255) -- Blue/cyan
	elseif battery > 0.25 then
		scannerLight.Color = Color3.fromRGB(255, 255, 0) -- Yellow
	else
		scannerLight.Color = Color3.fromRGB(255, 0, 0) -- Red
	end
end

-- Update crewmate lights
local function updateCrewmateLights()
	-- Destroy old lights
	for _, light in pairs(crewmateLights) do
		if light and light.Parent then
			light:Destroy()
		end
	end
	crewmateLights = {}
	
	-- Create new lights for crewmates
	for _, otherPlayer in ipairs(Players:GetPlayers()) do
		if otherPlayer ~= player then
			local character = otherPlayer.Character
			if character then
				local rootPart = character:FindFirstChild("HumanoidRootPart")
				if rootPart then
					local isCrewmate = otherPlayer:GetAttribute("Aboard") and 
						otherPlayer:GetAttribute("CrewRole") ~= "Impostor"
					
					local light = Instance.new("PointLight")
					light.Name = "CrewmateLight"
					light.Brightness = 1.5
					light.Range = isCrewmate and 10 or 15
					light.Color = isCrewmate and Color3.fromRGB(150, 245, 255) or Color3.fromRGB(255, 80, 80)
					light.Parent = rootPart
					
					crewmateLights[otherPlayer.UserId] = light
				end
			end
		end
	end
end

-- Update all crewmate lights when players join or attributes change
Players.PlayerAdded:Connect(function()
	updateCrewmateLights()
end)

player.CharacterAdded:Connect(function(char)
	char:WaitForChild("HumanoidRootPart")
	updateCrewmateLights()
end)

-- Listen for Aboard and CrewRole attribute changes
for _, otherPlayer in ipairs(Players:GetPlayers()) do
	otherPlayer.Changed:Connect(function(prop)
		if prop == "Aboard" or prop == "CrewRole" then
			updateCrewmateLights()
		end
	end)
end

-- Initial crewmate lights update
updateCrewmateLights()

-- Scanner function
local function scanner()
	local startTime = os.clock()
	local tickCount = 0
	
	while scanning and battery > 0 do
		-- Update battery
		battery = math.max(0, battery - Config.BatteryDrainRate * Config.ScanRate)
		
		-- Update scanner light
		updateScannerLight()
		
		-- Play tick sound (at most 8 per second)
		tickCount = tickCount + 1
		if tickCount % 8 == 0 then
			scannerSound:Play()
		end
		
		-- Wait for next tick
		wait(Config.ScanRate)
	end
	
	-- Turn off scanner light when done
	scannerLight.Brightness = 0
end

-- Input handling
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	
	if input.UserInputType == Enum.UserInputType.MouseButton1 or 
	   input.UserInputType == Enum.UserInputType.GamepadButtonR2 then
		if not scanning and battery > 0 then
			scanning = true
			spawn(scanner)
		end
	end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	
	if input.UserInputType == Enum.UserInputType.MouseButton1 or 
	   input.UserInputType == Enum.UserInputType.GamepadButtonR2 then
		scanning = false
	end
end)

-- Initialize gun
gun = createGun()

-- Update scanner light initially
updateScannerLight()

print("Pocket Coast client initialized!")
print("Battery:", battery)
print("Scanner light ready")

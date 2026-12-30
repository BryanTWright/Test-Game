-- CrewmateLights: Visual indicators for crewmates and impostors

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Load shared modules
local Config = require(ReplicatedStorage.Config)
local Palette = require(ReplicatedStorage.Palette)

local player = Players.LocalPlayer
local crewmateLights = {}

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

print("Crewmate lights initialized!")

-- PlayerManager: Player management and roles

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Load shared modules
local Config = require(ReplicatedStorage.Config)
local Palette = require(ReplicatedStorage.Palette)
local Roles = require(ReplicatedStorage.Roles)

-- Player data storage
local playerData = {}

-- Initialize player data
local function initializePlayer(player)
	playerData[player.UserId] = {
		battery = Config.BatteryMax,
		scanning = false,
		role = Roles.crewmate,
		aboard = true,
	}
	
	-- Set player attributes
	player:SetAttribute("Aboard", true)
	player:SetAttribute("CrewRole", Roles.crewmate)
end

-- Assign random roles
local function assignRoles()
	local players = Players:GetPlayers()
	local numImpostors = math.max(1, math.floor(#players / 5)) -- 1 impostor per 5 players
	
	-- Shuffle players
	local shuffledPlayers = {}
	for _, player in ipairs(players) do
		table.insert(shuffledPlayers, player)
	end
	
	for i = #shuffledPlayers, 2, -1 do
		local j = math.random(1, i)
		shuffledPlayers[i], shuffledPlayers[j] = shuffledPlayers[j], shuffledPlayers[i]
	end
	
	-- Assign roles
	for i, player in ipairs(shuffledPlayers) do
		if i <= numImpostors then
			playerData[player.UserId].role = Roles.impostor
			player:SetAttribute("CrewRole", Roles.impostor)
		else
			-- Assign random crew role
			local crewRoles = {Roles.medic, Roles.scout, Roles.engineer, Roles.hybrid}
			local role = crewRoles[math.random(1, #crewRoles)]
			playerData[player.UserId].role = role
			player:SetAttribute("CrewRole", role)
		end
	end
	
	print("Roles assigned:")
	for _, player in ipairs(players) do
		print(player.Name, "-", player:GetAttribute("CrewRole"))
	end
end

-- Update player battery
local function updateBattery(player, amount)
	local data = playerData[player.UserId]
	if data then
		data.battery = math.clamp(data.battery + amount, 0, Config.BatteryMax)
		player:SetAttribute("Battery", data.battery)
	end
end

-- Check if player is scanning
local function isScanning(player)
	local data = playerData[player.UserId]
	return data and data.scanning or false
end

-- Set player scanning state
local function setScanning(player, state)
	local data = playerData[player.UserId]
	if data then
		data.scanning = state
	end
end

-- Get player role
local function getRole(player)
	local data = playerData[player.UserId]
	return data and data.role or Roles.crewmate
end

-- Check if player is impostor
local function isImpostor(player)
	local data = playerData[player.UserId]
	return data and data.role == Roles.impostor or false
end

-- Player events
Players.PlayerAdded:Connect(function(player)
	initializePlayer(player)
end)

Players.PlayerRemoving:Connect(function(player)
	playerData[player.UserId] = nil
end)

-- Initialize existing players
for _, player in ipairs(Players:GetPlayers()) do
	initializePlayer(player)
end

-- Assign roles after a delay
task.delay(5, assignRoles)

print("PlayerManager initialized!")

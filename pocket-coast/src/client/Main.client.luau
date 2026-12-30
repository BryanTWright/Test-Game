-- Main: Client-side initialization

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Load shared modules
local Config = require(ReplicatedStorage.Config)
local Palette = require(ReplicatedStorage.Palette)
local Roles = require(ReplicatedStorage.Roles)

-- Load client modules
local scanner = require(script.Scanner)
local crewmateLights = require(script.CrewmateLights)

print("Pocket Coast client initialized!")
print("Config loaded:", Config.ScanRate, Config.BatteryMax)
print("Palette loaded:", Palette.Colors.scan)
print("Roles loaded:", Roles.crewmate, Roles.impostor)

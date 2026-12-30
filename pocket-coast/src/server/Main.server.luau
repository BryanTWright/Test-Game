-- Main: Server-side game initialization

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")

-- Load shared modules
local Config = require(ReplicatedStorage.Config)
local Palette = require(ReplicatedStorage.Palette)
local Roles = require(ReplicatedStorage.Roles)

-- Set world physics
workspace.Gravity = Config.Gravity

-- Load server modules
local maze = require(script.Maze)
local layout = require(script.Layout)
local gallery = require(script.Gallery)
local vault = require(script.Vault)
local playerManager = require(script.PlayerManager)

-- Create the maze layout
local layoutData = layout.generate(Config.MapWidth, Config.MapDepth)

-- Create the maze base
local mazePart = Instance.new("Part")
mazePart.Name = "MazeBase"
mazePart.Anchored = true
mazePart.CanCollide = true
mazePart.Size = Vector3.new(layoutData.width, 1, layoutData.depth)
mazePart.CFrame = CFrame.new(layoutData.width / 2 - 0.5, 0.5, layoutData.depth / 2 - 0.5)
mazePart.Color = Palette.Colors.black
mazePart.Material = Enum.Material.Concrete
mazePart.Parent = workspace

-- Create walls
for _, wall in ipairs(layoutData.walls) do
	local wallPart = Instance.new("Part")
	wallPart.Name = "Wall"
	wallPart.Anchored = true
	wallPart.CanCollide = true
	wallPart.Size = Vector3.new(wall.width, 3, wall.depth)
	wallPart.CFrame = CFrame.new(wall.x + wall.width / 2, 2, wall.z + wall.depth / 2)
	wallPart.Color = Palette.Colors.stone
	wallPart.Material = Enum.Material.Concrete
	wallPart.Parent = workspace
end

-- Create the start zone
local startZone = Instance.new("Part")
startZone.Name = "StartZone"
startZone.Anchored = true
startZone.CanCollide = false
startZone.Size = Vector3.new(10, 1, 10)
startZone.CFrame = CFrame.new(5, 1, 5)
startZone.Color = Palette.Colors.green
startZone.Transparency = 0.7
startZone.Parent = workspace

-- Create the exit zone
local exitZone = Instance.new("Part")
exitZone.Name = "ExitZone"
exitZone.Anchored = true
exitZone.CanCollide = false
exitZone.Size = Vector3.new(10, 1, 10)
exitZone.CFrame = CFrame.new(layoutData.width - 5, 1, layoutData.depth - 5)
exitZone.Color = Palette.Colors.red
exitZone.Transparency = 0.7
exitZone.Parent = workspace

-- Create the gallery (decorations)
gallery.create()

-- Create the vault
vault.create()

print("Pocket Coast initialized!")
print("Width:", layoutData.width, "Depth:", layoutData.depth)
print("Walls:", #layoutData.walls)

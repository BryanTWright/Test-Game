-- Atmosphere you can see in the dark: drifting dust, low mist and darkened screen edges.
-- Only particles and screen shading, so the scanner never hits any of it.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local phone = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local rgb = Color3.fromRGB

local function cloud(size, settings)
	local holder = Instance.new("Part")
	holder.Name = "Ambience"
	holder.Anchored, holder.CanCollide, holder.CanQuery, holder.CanTouch = true, false, false, false
	holder.Transparency = 1
	holder.Size = size
	local emitter = Instance.new("ParticleEmitter")
	emitter.LightInfluence = 0
	emitter.LockedToPart = false
	for key, value in settings do emitter[key] = value end
	emitter.Parent = holder
	holder.Parent = workspace
	return holder
end

local function fade(most)
	return NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, most),
		NumberSequenceKeypoint.new(0.7, most), NumberSequenceKeypoint.new(1, 1) })
end

local dust = cloud(Vector3.new(36, 10, 36), {
	Texture = "rbxasset://textures/particles/sparkles_main.dds",
	Color = ColorSequence.new(rgb(170, 190, 210)),
	Size = NumberSequence.new(0.09),
	Transparency = fade(0.45),
	Lifetime = NumberRange.new(5, 9),
	Speed = NumberRange.new(0.1, 0.5),
	SpreadAngle = Vector2.new(180, 180),
	Rate = if phone then 10 else 26,
})

local mist = cloud(Vector3.new(50, 1, 50), {
	Texture = "rbxasset://textures/particles/smoke_main.dds",
	Color = ColorSequence.new(rgb(90, 105, 130)),
	Size = NumberSequence.new(6, 10),
	Transparency = fade(0.93),
	Lifetime = NumberRange.new(7, 12),
	Speed = NumberRange.new(0.2, 0.9),
	SpreadAngle = Vector2.new(90, 90),
	Rotation = NumberRange.new(0, 360),
	RotSpeed = NumberRange.new(-8, 8),
	Rate = if phone then 2 else 5,
})

local gui = Instance.new("ScreenGui")
gui.Name = "Vignette"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = -1 -- under all the words and buttons
gui.Parent = player:WaitForChild("PlayerGui")

-- Each edge: position, size, and which way the shade fades.
for _, edge in { { 0, 0, 1, 0.22, 90 }, { 0, 0.78, 1, 0.22, 270 }, { 0, 0, 0.18, 1, 0 }, { 0.82, 0, 0.18, 1, 180 } } do
	local shade = Instance.new("Frame")
	shade.Position, shade.Size = UDim2.fromScale(edge[1], edge[2]), UDim2.fromScale(edge[3], edge[4])
	shade.BackgroundColor3 = Color3.new()
	shade.BorderSizePixel = 0
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = edge[5]
	gradient.Transparency = NumberSequence.new(0.15, 1)
	gradient.Parent = shade
	shade.Parent = gui
end

RunService.RenderStepped:Connect(function()
	local body = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local at = if body then body.Position else camera.CFrame.Position
	dust.Position = at + Vector3.new(0, 2, 0)
	mist.Position = at - Vector3.new(0, 2.6, 0)
end)

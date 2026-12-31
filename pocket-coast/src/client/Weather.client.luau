-- The sky and weather: sun or moon, stars, fog, clouds, rain and snow, headlights,
-- and a slippery road when it is wet. The server says which; this draws it.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Conditions = require(Shared.Conditions)
local Drive = require(Shared.Drive)
local state = ReplicatedStorage:WaitForChild("Race")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local function colour(c)
	return Color3.fromRGB(c[1], c[2], c[3])
end

local sky = Instance.new("Sky")
sky.CelestialBodiesShown = false -- the sun and moon are drawn below, where you can see them
sky.StarCount = 4000
sky.Parent = Lighting

---------------------------------------------------------------- the sun and the moon

local holder = Instance.new("Part")
holder.Anchored, holder.CanCollide, holder.CanQuery, holder.CanTouch = true, false, false, false
holder.Transparency = 1
holder.Size = Vector3.one
holder.Parent = workspace

local gui = Instance.new("BillboardGui")
gui.Size = UDim2.fromOffset(260, 260)
gui.LightInfluence = 0
gui.MaxDistance = 100000
gui.Adornee = holder
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function disc(size, see)
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position, frame.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(size, size)
	frame.BackgroundTransparency = see
	frame.BorderSizePixel = 0
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = frame
	frame.Parent = gui
	return frame
end
local glows = { disc(1, 0.92), disc(0.72, 0.85), disc(0.54, 0.7) }
local face = disc(0.38, 0)
local craters = {}
for _, c in { { 0.3, 0.35, 0.22 }, { 0.62, 0.55, 0.3 }, { 0.4, 0.72, 0.16 } } do
	local crater = disc(c[3], 0.55)
	crater.Position = UDim2.fromScale(c[1], c[2])
	crater.BackgroundColor3 = Color3.fromRGB(165, 175, 200)
	crater.Parent = face
	table.insert(craters, crater)
end

---------------------------------------------------------------- rain and snow

local cloudBox = Instance.new("Part")
cloudBox.Anchored, cloudBox.CanCollide, cloudBox.CanQuery, cloudBox.CanTouch = true, false, false, false
cloudBox.Transparency = 1
cloudBox.Size = Vector3.new(120, 1, 120)
cloudBox.Parent = workspace

local function emitter(settings)
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.EmissionDirection = Enum.NormalId.Bottom
	e.LightInfluence = 0.2
	e.Enabled = false
	for key, value in settings do e[key] = value end
	e.Parent = cloudBox
	return e
end
local falls = {
	rain = emitter({ Color = ColorSequence.new(Color3.fromRGB(190, 215, 255)), Size = NumberSequence.new(0.7),
		Squash = NumberSequence.new(2.5), Orientation = Enum.ParticleOrientation.VelocityParallel,
		Transparency = NumberSequence.new(0.35), Lifetime = NumberRange.new(0.8), Speed = NumberRange.new(75, 90),
		Rate = 700 }),
	snow = emitter({ Color = ColorSequence.new(Color3.new(1, 1, 1)), Size = NumberSequence.new(0.35),
		Transparency = NumberSequence.new(0.1), Lifetime = NumberRange.new(4), Speed = NumberRange.new(9, 14),
		SpreadAngle = Vector2.new(25, 25), Rate = 260 }),
}

---------------------------------------------------------------- putting it on

local preview = {} -- your own choice while practising: press N for the sky, M for the weather
local current, look, weather = "", nil, nil

local function apply()
	local skyId = preview.sky or state:GetAttribute("Sky") or "day"
	local weatherId = preview.weather or state:GetAttribute("Weather") or "clear"
	if skyId .. weatherId == current then return end
	current = skyId .. weatherId
	look, weather = Conditions.sky(skyId), Conditions.weather(weatherId)

	local slow = TweenInfo.new(2)
	TweenService:Create(Lighting, slow, {
		ClockTime = look.clock, Brightness = look.light, OutdoorAmbient = colour(look.ambient),
		FogColor = colour(look.fog), FogStart = weather.fog[1], FogEnd = weather.fog[2],
	}):Play()
	local tint = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
	if tint then TweenService:Create(tint, slow, { TintColor = colour(look.tint) }):Play() end
	local clouds = workspace.Terrain:FindFirstChildOfClass("Clouds")
	if clouds then
		TweenService:Create(clouds, slow, { Cover = weather.cloud, Color = colour(look.fog):Lerp(Color3.new(1, 1, 1), 0.35) }):Play()
	end

	for _, part in glows do
		part.BackgroundColor3 = colour(look.body.rgb)
	end
	face.BackgroundColor3 = colour(look.body.rgb)
	for _, crater in craters do crater.Visible = look.body.moon end
	gui.Enabled = weather.shows
	for name, e in falls do e.Enabled = weather.fall == name end
	Drive.Feel.GripScale = weather.grip -- kept apart from the vehicle, which sets Grip
end

UserInputService.InputBegan:Connect(function(input, typing)
	if typing or state:GetAttribute("Phase") ~= "lobby" then return end
	local list, key
	if input.KeyCode == Enum.KeyCode.N then list, key = Conditions.Skies, "sky"
	elseif input.KeyCode == Enum.KeyCode.M then list, key = Conditions.Weathers, "weather"
	else return end
	local now = preview[key] or state:GetAttribute(if key == "sky" then "Sky" else "Weather")
	for i, entry in list do
		if entry.id == now then preview[key] = list[i % #list + 1].id end
	end
	preview[key] = preview[key] or list[1].id
	apply()
end)

local function headlights(on)
	for _, model in workspace:GetChildren() do
		if not model:IsA("Model") then continue end
		for _, item in model:GetDescendants() do
			if item.Name == "Headlight" then item.Enabled = on end
		end
	end
end

-- City windows light up after dark.
local CollectionService = game:GetService("CollectionService")
local lit, seen = nil, 0
local function windows(on)
	local all = CollectionService:GetTagged("Window")
	if on == lit and #all == seen then return end
	lit, seen = on, #all
	for _, pane in all do
		pane.Material = if on then Enum.Material.Neon else Enum.Material.Glass
		pane.Color = if on then Color3.fromRGB(255, 214, 130) else Color3.fromRGB(70, 92, 115)
	end
end

-- The northern lights show over the Arctic after dark.
local function aurora(on)
	for _, curtain in CollectionService:GetTagged("Aurora") do
		curtain.Transparency = if on then 0.72 else 1
	end
end

local checked = 0
RunService.RenderStepped:Connect(function()
	if state:GetAttribute("Phase") ~= "lobby" then table.clear(preview) end
	apply()
	-- The sun or moon hangs ahead and a little to the right, as far off as the horizon.
	local up, round = math.rad(look.body.up), math.rad(22)
	holder.Position = camera.CFrame.Position
		+ Vector3.new(math.sin(round) * math.cos(up), math.sin(up), -math.cos(round) * math.cos(up)) * 800
	cloudBox.Position = camera.CFrame.Position + camera.CFrame.LookVector * 35 + Vector3.new(0, 30, 0)
	if os.clock() > checked then
		checked = os.clock() + 0.5
		headlights(look.headlights or weather.id == "fog")
		windows(look.headlights)
		aurora(look.headlights)
	end
end)

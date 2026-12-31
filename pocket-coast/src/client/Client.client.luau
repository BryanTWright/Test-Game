-- Your car: controls, camera and the things on screen.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local Drive = require(ReplicatedStorage.Shared.Drive)
local Track = require(ReplicatedStorage.Shared.Track)

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local points = Track.points()
local rgb = Color3.fromRGB
local START = math.atan2(-(points[2].x - points[1].x), -(points[2].z - points[1].z))

-- The toy car. Forward is -Z.
local model = Instance.new("Model")
model.Name = "MyCar"
local function piece(size, offset, colour, material, shape)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery = true, false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Size, p.CFrame, p.Color = size, offset, colour
	p.Material = material or Enum.Material.SmoothPlastic
	p.Parent = model
	return p
end
local body = piece(Vector3.new(4.2, 1.2, 7), CFrame.new(0, 1.5, 0), rgb(240, 110, 50))
model.PrimaryPart = body
body.PivotOffset = CFrame.new(0, -1.5, 0) -- the pivot is on the ground
piece(Vector3.new(3.4, 1.3, 3), CFrame.new(0, 2.7, 0.6), rgb(245, 240, 225))
piece(Vector3.new(3.1, 0.9, 0.2), CFrame.new(0, 2.75, -0.95), rgb(70, 120, 150), Enum.Material.Glass)
piece(Vector3.new(4.6, 0.3, 1), CFrame.new(0, 2.6, 3.4), rgb(245, 240, 225))
for side = -1, 1, 2 do
	piece(Vector3.new(0.8, 0.4, 0.2), CFrame.new(side * 1.3, 1.6, -3.55), rgb(255, 245, 190), Enum.Material.Neon)
end
local wheels = {}
for _, at in { { -2.4, -2.3 }, { 2.4, -2.3 }, { -2.4, 2.4 }, { 2.4, 2.4 } } do
	local wheel = piece(Vector3.new(1.1, 2.2, 2.2), CFrame.new(at[1], 1.1, at[2]), rgb(35, 35, 40), nil, Enum.PartType.Cylinder)
	table.insert(wheels, { part = wheel, offset = body.CFrame:ToObjectSpace(wheel.CFrame), front = at[2] < 0 })
end
local flame = piece(Vector3.new(1.4, 0.9, 2), CFrame.new(0, 1.4, 4.6), rgb(255, 170, 40), Enum.Material.Neon)
model.Parent = workspace

-- On screen.
local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local function label(position, size, textSize)
	local t = Instance.new("TextLabel")
	t.AnchorPoint = Vector2.new(0.5, 0.5)
	t.Position, t.Size = position, size
	t.BackgroundTransparency = 1
	t.TextColor3, t.TextStrokeTransparency = rgb(255, 255, 255), 0.4
	t.Font, t.TextSize, t.Text = Enum.Font.GothamBold, textSize, ""
	t.Parent = gui
	return t
end
local times = label(UDim2.fromScale(0.5, 0.07), UDim2.fromScale(0.9, 0.06), 24)
local speedText = label(UDim2.fromScale(0.5, 0.86), UDim2.fromScale(0.3, 0.06), 34)
local hint = label(UDim2.fromScale(0.5, 0.96), UDim2.fromScale(0.96, 0.05), 16)
local back = Instance.new("Frame")
back.AnchorPoint = Vector2.new(0.5, 0.5)
back.Position, back.Size = UDim2.fromScale(0.5, 0.91), UDim2.fromOffset(220, 10)
back.BackgroundColor3, back.BorderSizePixel = rgb(30, 40, 60), 0
back.Parent = gui
local fill = Instance.new("Frame")
fill.BorderSizePixel = 0
fill.Parent = back

local touch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
hint.Text = if touch then "Turn while holding DRIFT, then let go to boost"
	else "Arrows or WASD to drive · hold Space in a turn to drift, let go to boost · R to restart"

local held = {}
local function button(name, text, x, y)
	local b = Instance.new("TextButton")
	b.AnchorPoint = Vector2.new(0.5, 0.5)
	b.Position, b.Size = UDim2.fromScale(x, y), UDim2.fromOffset(84, 84)
	b.BackgroundColor3, b.BackgroundTransparency = rgb(20, 30, 50), 0.4
	b.TextColor3, b.Font, b.TextSize, b.Text = rgb(255, 255, 255), Enum.Font.GothamBold, 20, text
	b.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = b
	b.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then held[name] = input end
	end)
	-- A finger that slides off still lets go.
	UserInputService.InputEnded:Connect(function(input)
		if held[name] == input then held[name] = nil end
	end)
end
if touch then
	button("left", "<", 0.1, 0.72)
	button("right", ">", 0.25, 0.72)
	button("drift", "DRIFT", 0.9, 0.6)
	button("brake", "BRAKE", 0.77, 0.74)
end

local function key(...)
	for _, code in { ... } do
		if UserInputService:IsKeyDown(Enum.KeyCode[code]) then return true end
	end
	return false
end

local function controls()
	local steer = (if key("D", "Right") or held.right then 1 else 0) - (if key("A", "Left") or held.left then 1 else 0)
	local throttle = (if key("W", "Up") or (touch and not held.brake) then 1 else 0)
		- (if key("S", "Down") or held.brake then 1 else 0)
	local drift = key("Space", "LeftShift") or held.drift ~= nil
	for _, state in UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1) do
		if state.KeyCode == Enum.KeyCode.Thumbstick1 and math.abs(state.Position.X) > 0.15 then
			steer = state.Position.X
		elseif state.KeyCode == Enum.KeyCode.ButtonR2 and state.Position.Z > 0.1 then
			throttle = state.Position.Z
		elseif state.KeyCode == Enum.KeyCode.ButtonL2 and state.Position.Z > 0.1 then
			throttle = -state.Position.Z
		elseif state.KeyCode == Enum.KeyCode.ButtonA and state.UserInputState == Enum.UserInputState.Begin then
			drift = true
		end
	end
	return { throttle = throttle, steer = steer, drift = drift }
end

-- The car and the lap clock.
local car, lapStart, best, halfway, last
local look = START
local function restart()
	car = Drive.new(points[1].x, points[1].z, START)
	lapStart, halfway, last, look = nil, false, 1, START
end
restart()
UserInputService.InputBegan:Connect(function(input, typing)
	if not typing and (input.KeyCode == Enum.KeyCode.R or input.KeyCode == Enum.KeyCode.ButtonY) then restart() end
end)

local function clock(seconds)
	return string.format("%d:%05.2f", seconds // 60, seconds % 60)
end

local function lap()
	local _, _, _, index = Track.nearest(points, car.x, car.z)
	local n = #points
	if index > n * 0.4 and index < n * 0.6 then halfway = true end
	if last > n * 0.9 and index < n * 0.1 and halfway then
		local took = os.clock() - lapStart
		if not best or took < best then best = took end
		lapStart, halfway = os.clock(), false
	end
	last = index
	if not lapStart and Drive.speed(car) > 1 then lapStart = os.clock() end
	times.Text = `Lap {clock(if lapStart then os.clock() - lapStart else 0)}`
		.. (if best then `     Best {clock(best)}` else "")
end

local wheelTurn, roll = 0, 0
RunService:BindToRenderStep("Drive", Enum.RenderPriority.Camera.Value + 1, function(dt)
	dt = math.min(dt, 1 / 20)
	local input = controls()
	local onSand = false
	-- Small steps, so a slow device drives the same as a fast one.
	local steps = math.ceil(dt / (1 / 120))
	for _ = 1, steps do
		Drive.step(car, input, dt / steps, onSand)
		onSand = Track.keepIn(points, car)
	end

	-- In a drift the body swings further into the turn, which reads as a slide.
	roll += ((if car.drifting then -input.steer * 0.3 else 0) - roll) * math.min(1, dt * 8)
	model:PivotTo(CFrame.new(car.x, 0.2, car.z) * CFrame.Angles(0, car.heading + roll, 0))
	wheelTurn += (-input.steer * 0.45 - wheelTurn) * math.min(1, dt * 10)
	for _, wheel in wheels do
		wheel.part.CFrame = body.CFrame * CFrame.new(wheel.offset.Position)
			* CFrame.Angles(0, if wheel.front then wheelTurn else 0, 0)
	end
	flame.Transparency = if car.boost > 0 then 0 else 1
	flame.CFrame = body.CFrame * CFrame.new(0, -0.1, 4.6)

	-- The camera swings round a little behind the car, and widens as you speed up.
	local turn = (car.heading - look + math.pi) % (2 * math.pi) - math.pi
	look += turn * (1 - math.exp(-6 * dt))
	local fx, fz = Drive.axes(look)
	local forward = Vector3.new(fx, 0, fz)
	local at = Vector3.new(car.x, 0, car.z)
	local speed = Drive.speed(car)
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.lookAt(at - forward * 17 + Vector3.new(0, 7.5, 0), at + forward * 9 + Vector3.new(0, 2.5, 0))
	local wide = 68 + 18 * math.clamp(speed / Drive.Feel.BoostSpeed, 0, 1) + (if car.boost > 0 then 8 else 0)
	camera.FieldOfView += (wide - camera.FieldOfView) * math.min(1, dt * 5)

	speedText.Text = `{math.floor(speed + 0.5)}`
	fill.Size = UDim2.fromScale(if car.boost > 0 then car.boost / Drive.Feel.BoostSeconds else car.charge, 1)
	fill.BackgroundColor3 = if car.boost > 0 then rgb(255, 170, 40)
		elseif car.charge >= Drive.Feel.MinCharge then rgb(90, 230, 255) else rgb(150, 160, 180)
	lap()
end)

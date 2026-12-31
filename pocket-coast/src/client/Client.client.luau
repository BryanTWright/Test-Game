-- Your car: controls, camera, the race on screen and everyone else's cars.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarBody = require(Shared.CarBody)
local Course = require(Shared.Course)
local Drive = require(Shared.Drive)
local Format = require(Shared.Format)
local Grid = require(Shared.Grid)
local Paints = require(Shared.Paints)
local Routes = require(Shared.Routes)
local SledBody = require(Shared.SledBody)
local Tour = require(Shared.Tour)
local Track = require(Shared.Track)

local state = ReplicatedStorage:WaitForChild("Race")
local joinRemote = ReplicatedStorage:WaitForChild("Join")
local checkpointRemote = ReplicatedStorage:WaitForChild("Checkpoint")
local poseRemote = ReplicatedStorage:WaitForChild("Pose")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local rgb = Color3.fromRGB

-- Everyone gets a different paint.
local function paint(userId)
	local c = Paints.Colours[math.abs(userId) % #Paints.Colours + 1].rgb
	return rgb(c[1], c[2], c[3])
end

-- The body that goes with a stretch: your car, or in the Arctic a sled or snowmobile.
local function body(stretch, userId, name)
	local vehicle = Tour.vehicle(stretch)
	if vehicle == "sled" or vehicle == "snowmobile" then return SledBody.new(vehicle, paint(userId), name) end
	return CarBody.new(paint(userId), name)
end

local mine = body(1, player.UserId, "MyCar")
mine.model.Parent = workspace
local baseFeel = table.clone(Drive.Feel)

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
local top = label(UDim2.fromScale(0.5, 0.07), UDim2.fromScale(0.9, 0.06), 24)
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
	else "Arrows or WASD to drive · hold Space in a turn to drift, let go to boost · R to go back"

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

-- The race bits of the screen.
local detail = label(UDim2.fromScale(0.5, 0.13), UDim2.fromScale(0.9, 0.05), 18)
local big = label(UDim2.fromScale(0.5, 0.35), UDim2.fromScale(0.9, 0.14), 64)
local board = label(UDim2.fromScale(0.5, 0.45), UDim2.fromScale(0.9, 0.4), 20)
local join = Instance.new("TextButton")
join.AnchorPoint = Vector2.new(0.5, 0.5)
join.Position, join.Size = UDim2.fromScale(0.5, 0.74), UDim2.fromOffset(220, 56)
join.BackgroundColor3 = rgb(240, 110, 50)
join.TextColor3, join.Font, join.TextSize = rgb(255, 255, 255), Enum.Font.GothamBlack, 24
join.Text = if touch then "RACE" else "RACE  (Enter)"
join.Parent = gui
local corner = Instance.new("UICorner")
corner.Parent = join
join.Activated:Connect(function() joinRemote:FireServer("beach") end)
local arctic = join:Clone()
arctic.Position = UDim2.new(0.5, 0, 0.74, 66)
arctic.BackgroundColor3 = rgb(60, 130, 200)
arctic.Text = if touch then "ARCTIC DASH" else "ARCTIC DASH  (B)"
arctic.Parent = gui
arctic.Activated:Connect(function() joinRemote:FireServer("arctic") end)

-- Your run. racing is true from the grid until the results are over.
local car, course, look
local route = Routes.new()
local racing = false
local passed = 0
local kind = "beach"
local message, messageUntil = "", 0

local function say(text, seconds)
	message, messageUntil = text, os.clock() + seconds
end

-- Puts the car s studs along a stretch.
local function setDown(number, s, speed)
	-- Change vehicle if this stretch calls for another one.
	if not course or Tour.vehicle(course.number) ~= Tour.vehicle(number) then
		mine.model:Destroy()
		mine = body(number, player.UserId, "MyCar")
		mine.model.Parent = workspace
		local feel = Tour.feel(Tour.vehicle(number))
		for key, value in baseFeel do
			if key ~= "GripScale" then Drive.Feel[key] = feel[key] or value end
		end
	end
	course = Course.get(number)
	local x, z, heading = Course.sample(course, s)
	car = Drive.new(x, z, heading)
	local fx, fz = Drive.axes(heading)
	car.vx, car.vz = fx * speed, fz * speed
	look = heading
end

local function practise()
	racing, passed, kind = false, 0, "beach"
	route = Routes.new()
	setDown(1, Course.get(1).startAt, 0)
end

local function takeGrid()
	local slot = player:GetAttribute("Slot") or 0
	if slot < 1 then return practise() end
	racing, passed, kind = true, 0, Tour.kind(state:GetAttribute("Course"))
	route = Routes.new()
	local first = Tour.stretch(kind, route, 0)
	setDown(first, Course.get(first).startAt, 0)
	local x, z, heading = Course.sample(course, course.startAt)
	car.x, car.z = Grid.slot(slot, x, z, heading)
end

-- Back to the last checkpoint.
local function restart()
	if not racing then return practise() end
	local k = passed % Course.PerStretch
	setDown(Tour.stretch(kind, route, passed), if k == 0 then course.startAt else Course.checkpoint(course, k), 0)
end

practise()
state:GetAttributeChangedSignal("Phase"):Connect(function()
	local phase = state:GetAttribute("Phase")
	if phase == "grid" then
		takeGrid()
	elseif phase == "lobby" then
		practise()
	elseif phase == "racing" and racing then
		say("GO!", 1.2)
	end
end)

UserInputService.InputBegan:Connect(function(input, typing)
	if typing then return end
	if input.KeyCode == Enum.KeyCode.R or input.KeyCode == Enum.KeyCode.ButtonY then
		restart()
	elseif input.KeyCode == Enum.KeyCode.Return or input.KeyCode == Enum.KeyCode.ButtonX then
		joinRemote:FireServer("beach")
	elseif input.KeyCode == Enum.KeyCode.B then
		joinRemote:FireServer("arctic")
	end
end)

-- Passing checkpoints, and taking a fork at the end of a stretch.
local function progress(distance)
	if not racing or state:GetAttribute("Phase") ~= "racing" or Tour.done(kind, route, passed) then return end
	local k = passed % Course.PerStretch + 1
	if distance < Course.checkpoint(course, k) then return end
	passed += 1
	if k < Course.PerStretch then
		checkpointRemote:FireServer(passed)
		say(`Checkpoint! +{Course.BonusSeconds}`, 1.5)
		return
	end
	if kind == "arctic" then
		checkpointRemote:FireServer(passed, "left")
		if Tour.done(kind, route, passed) then
			say("FINISH! You reached the North Pole!", 6)
		else
			local onward = Tour.stretch(kind, route, passed)
			setDown(onward, Course.get(onward).startAt, 0)
			say(if Tour.vehicle(onward) == "snowmobile" then "Hop on the snowmobile!" else "Into the snow truck!", 2.5)
		end
		return
	end
	-- Which side of the road you are on picks the way.
	local x, z, heading = Course.sample(course, course.endAt)
	local _, _, rx, rz = Drive.axes(heading)
	local across = (car.x - x) * rx + (car.z - z) * rz
	local side = if across > 0 then "right" else "left"
	checkpointRemote:FireServer(passed, side)
	Routes.choose(route, side)
	if Routes.done(route) then
		say(`FINISH! {Routes.Endings[Routes.ending(route)].name}`, 6)
	else
		-- On to the next stretch without stopping.
		setDown(Routes.stretch(route), Course.get(Routes.stretch(route)).startAt, Drive.speed(car))
		say(`{course.name}   +{Course.BonusSeconds}`, 2)
	end
end

-- Everyone else's cars.
local others = {}
poseRemote.OnClientEvent:Connect(function(who, stretch, x, z, heading)
	local other = others[who]
	if not other then
		other = { body = body(stretch, who.UserId, who.Name), x = x, z = z, heading = heading }
		others[who] = other
	end
	if other.stretch ~= stretch then
		other.x, other.z = x, z
		if other.stretch and Tour.vehicle(other.stretch) ~= Tour.vehicle(stretch) then
			other.body.model:Destroy()
			other.body = body(stretch, who.UserId, who.Name)
		end
	end
	other.stretch, other.tx, other.tz, other.theading = stretch, x, z, heading
end)
Players.PlayerRemoving:Connect(function(who)
	if others[who] then others[who].body.model:Destroy() end
	others[who] = nil
end)

local function showOthers(dt)
	local k = math.min(1, dt * 12)
	for _, other in others do
		if other.stretch ~= course.number then
			other.body.model.Parent = nil
			continue
		end
		other.x += (other.tx - other.x) * k
		other.z += (other.tz - other.z) * k
		local turn = (other.theading - other.heading + math.pi) % (2 * math.pi) - math.pi
		other.heading += turn * k
		other.body.model.Parent = workspace
		other.body.place(other.x, other.z, other.heading, 0, false)
	end
end

local function screen(distance)
	local phase = state:GetAttribute("Phase")
	local count = state:GetAttribute("Count")
	local open = (phase == "lobby" or phase == "countdown") and not player:GetAttribute("Joined")
	local chosen = Tour.kind(state:GetAttribute("Course"))
	join.Visible = open and (phase == "lobby" or chosen == "beach")
	arctic.Visible = open and (phase == "lobby" or chosen == "arctic")
	board.Text = if phase == "results" then state:GetAttribute("Board") else ""
	detail.Text = ""
	if racing and phase ~= "results" then
		local left = player:GetAttribute("Left") or 0
		top.Text = Format.countdown(left)
		top.TextColor3 = if left < 6 then rgb(255, 120, 90) else rgb(255, 255, 255)
		detail.Text = `{course.name}   checkpoint {passed} of {Tour.total(kind)}   {player:GetAttribute("Place") or ""}`
		if kind == "beach" and not Routes.done(route) and passed % Course.PerStretch == Course.PerStretch - 1
			and course.endAt - distance < Course.ForkWarning then
			detail.Text = "← keep left: gentle          keep right: hard →"
		end
	else
		top.TextColor3 = rgb(255, 255, 255)
		top.Text = if phase == "countdown" then `Race starts in {count}`
			elseif phase == "results" then "Results"
			elseif phase == "lobby" then "Practise, then press RACE"
			else "A race is on. Practise until the next one."
	end
	if phase == "grid" and racing then
		big.Text = tostring(count)
	elseif phase == "racing" and racing and (player:GetAttribute("Left") or 1) <= 0 and not Tour.done(kind, route, passed) then
		big.Text = "Out of time!"
	else
		big.Text = if os.clock() < messageUntil then message else ""
	end
end

local wheelTurn, lean, sent = 0, 0, 0
RunService:BindToRenderStep("Drive", Enum.RenderPriority.Camera.Value + 1, function(dt)
	dt = math.min(dt, 1 / 20)
	local phase = state:GetAttribute("Phase")
	local input = controls()
	local frozen = racing and phase == "grid"
	-- After the finish, or out of time, the car rolls to a stop.
	if racing and (Tour.done(kind, route, passed) or (phase == "racing" and (player:GetAttribute("Left") or 1) <= 0)) then
		input = { throttle = if Drive.speed(car) > 3 then -0.4 else 0, steer = input.steer, drift = false }
	end
	local onSand = false
	-- Small steps, so a slow device drives the same as a fast one.
	local steps = math.ceil(dt / (1 / 120))
	for _ = 1, if frozen then 0 else steps do
		Drive.step(car, input, dt / steps, onSand)
		onSand = Track.keepIn(course.points, car, true)
	end

	local _, _, _, index, bx, bz = Track.nearest(course.points, car.x, car.z, true)
	local distance = Course.distance(course, index, bx, bz)
	progress(distance)

	-- In a drift the body swings further into the turn, which reads as a slide.
	lean += ((if car.drifting then -input.steer * 0.3 else 0) - lean) * math.min(1, dt * 8)
	wheelTurn += (-input.steer * 0.45 - wheelTurn) * math.min(1, dt * 10)
	mine.place(car.x, car.z, car.heading + lean, wheelTurn, car.boost > 0, car.drifting)
	showOthers(dt)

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
	screen(distance)

	if os.clock() > sent then
		sent = os.clock() + 1 / 15
		poseRemote:FireServer(course.number, car.x, car.z, car.heading)
	end
end)

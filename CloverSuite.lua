-- Clean Minimal Aim UI (Studio / Test Environment)
-- Supports: Toggle button, FOV, Smoothness, Target Lock, and Keybinds

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- Remove existing UI on re-run
local existing = PlayerGui:FindFirstChild("AimTestUI")
if existing then
	existing:Destroy()
end

-- Shared State (hook these into your script/suite as needed)
local State = {
	Enabled = false,       -- Master toggle
	TargetLock = false,    -- Lock onto current target until lost/unlocked
	FOV = 140,             -- Field of view radius in pixels
	ShowFOV = true,        -- Visual FOV circle
	Smoothness = 0.25,     -- 0 = instant snap, 1 = very slow/smooth
	AimKey = Enum.KeyCode.E,
	LockKey = Enum.KeyCode.Q,
	MenuKey = Enum.KeyCode.RightShift
}

-- Optional callback hook for external scripts (e.g. CloverSuite)
local OnStateChanged = function(key, value)
	-- Example:
	-- Suite.Flags.AimLock = State.Enabled
	-- Suite.AimFov = State.FOV
	-- Suite.AimSmooth = math.clamp(State.Smoothness * 95, 0, 95)
end

local function SetState(key, value)
	State[key] = value
	if OnStateChanged then
		pcall(OnStateChanged, key, value)
	end
end

-- Colors
local Theme = {
	Bg = Color3.fromRGB(16, 17, 21),
	Panel = Color3.fromRGB(24, 26, 32),
	Stroke = Color3.fromRGB(42, 46, 56),
	Text = Color3.fromRGB(238, 240, 245),
	Subtext = Color3.fromRGB(145, 152, 168),
	Accent = Color3.fromRGB(88, 125, 255),
	Off = Color3.fromRGB(55, 59, 70),
	Danger = Color3.fromRGB(220, 80, 80)
}

local function Make(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		inst[k] = v
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function Corner(parent, radius)
	return Make("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, parent)
end

local function Stroke(parent, color, thickness)
	return Make("UIStroke", {
		Color = color or Theme.Stroke,
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	}, parent)
end

-- ScreenGui
local Gui = Make("ScreenGui", {
	Name = "AimTestUI",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

-- Visual FOV Circle (centered on screen)
local FovCircle = Make("Frame", {
	Name = "FovCircle",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(State.FOV * 2, State.FOV * 2),
	BackgroundTransparency = 1,
	Visible = State.Enabled and State.ShowFOV
}, Gui)
Make("UICorner", { CornerRadius = UDim.new(1, 0) }, FovCircle)
local FovStroke = Make("UIStroke", {
	Color = Theme.Accent,
	Thickness = 1.5,
	Transparency = 0.35
}, FovCircle)

local function RefreshFOV()
	FovCircle.Size = UDim2.fromOffset(State.FOV * 2, State.FOV * 2)
	FovCircle.Visible = State.Enabled and State.ShowFOV
	FovStroke.Color = State.TargetLock and Theme.Danger or Theme.Accent
end

-- Main Compact Window
local Window = Make("Frame", {
	Name = "MainWindow",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(290, 276),
	BackgroundColor3 = Theme.Bg,
	BorderSizePixel = 0,
	Active = true
}, Gui)
Corner(Window, 10)
Stroke(Window)

-- Top Bar (Draggable)
local TopBar = Make("Frame", {
	Name = "TopBar",
	Size = UDim2.new(1, 0, 0, 38),
	BackgroundColor3 = Theme.Panel,
	BorderSizePixel = 0
}, Window)
Corner(TopBar, 10)

Make("TextLabel", {
	Position = UDim2.fromOffset(12, 0),
	Size = UDim2.new(1, -70, 1, 0),
	BackgroundTransparency = 1,
	Text = "AIM CONTROLS",
	TextColor3 = Theme.Text,
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left
}, TopBar)

local HideBtn = Make("TextButton", {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -10, 0.5, 0),
	Size = UDim2.fromOffset(42, 24),
	BackgroundColor3 = Theme.Off,
	BorderSizePixel = 0,
	Text = "Hide",
	TextColor3 = Theme.Text,
	Font = Enum.Font.GothamMedium,
	TextSize = 11
}, TopBar)
Corner(HideBtn, 6)

-- Drag logic
do
	local dragging, dragInput, dragStart, startPos
	TopBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = Window.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	TopBar.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			Window.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)
end

-- Body Container
local Body = Make("Frame", {
	Position = UDim2.fromOffset(10, 46),
	Size = UDim2.new(1, -20, 1, -56),
	BackgroundTransparency = 1
}, Window)

Make("UIListLayout", {
	Padding = UDim.new(0, 8),
	SortOrder = Enum.SortOrder.LayoutOrder
}, Body)

-- Helper: Toggle Row
local function CreateToggle(title, initial, order, onToggle)
	local Row = Make("Frame", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = Theme.Panel,
		BorderSizePixel = 0,
		LayoutOrder = order
	}, Body)
	Corner(Row, 8)
	Stroke(Row)

	Make("TextLabel", {
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -66, 1, 0),
		BackgroundTransparency = 1,
		Text = title,
		TextColor3 = Theme.Text,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left
	}, Row)

	local Switch = Make("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(42, 22),
		BackgroundColor3 = initial and Theme.Accent or Theme.Off,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false
	}, Row)
	Corner(Switch, 11)

	local Knob = Make("Frame", {
		Position = initial and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3),
		Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0
	}, Switch)
	Corner(Knob, 8)

	local active = initial
	local function setVisual(state)
		active = state
		TweenService:Create(Switch, TweenInfo.new(0.12), {
			BackgroundColor3 = state and Theme.Accent or Theme.Off
		}):Play()
		TweenService:Create(Knob, TweenInfo.new(0.12), {
			Position = state and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3)
		}):Play()
	end

	Switch.MouseButton1Click:Connect(function()
		setVisual(not active)
		if onToggle then
			onToggle(active)
		end
	end)

	return {
		Set = function(state, fire)
			setVisual(state)
			if fire and onToggle then
				onToggle(active)
			end
		end,
		Get = function()
			return active
		end
	}
end

-- Helper: Slider Row
local function CreateSlider(title, minVal, maxVal, initial, step, order, onChanged)
	local Row = Make("Frame", {
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundColor3 = Theme.Panel,
		BorderSizePixel = 0,
		LayoutOrder = order
	}, Body)
	Corner(Row, 8)
	Stroke(Row)

	local TitleLbl = Make("TextLabel", {
		Position = UDim2.fromOffset(10, 5),
		Size = UDim2.new(0.7, -10, 0, 16),
		BackgroundTransparency = 1,
		Text = title,
		TextColor3 = Theme.Text,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left
	}, Row)

	local ValLbl = Make("TextLabel", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 5),
		Size = UDim2.new(0.3, 0, 0, 16),
		BackgroundTransparency = 1,
		Text = tostring(initial),
		TextColor3 = Theme.Subtext,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right
	}, Row)

	local BarBg = Make("Frame", {
		Position = UDim2.fromOffset(10, 28),
		Size = UDim2.new(1, -20, 0, 8),
		BackgroundColor3 = Theme.Off,
		BorderSizePixel = 0
	}, Row)
	Corner(BarBg, 4)

	local pct = math.clamp((initial - minVal) / (maxVal - minVal), 0, 1)
	local Fill = Make("Frame", {
		Size = UDim2.fromScale(pct, 1),
		BackgroundColor3 = Theme.Accent,
		BorderSizePixel = 0
	}, BarBg)
	Corner(Fill, 4)

	local dragging = false
	local function updateFromX(x)
		local rel = math.clamp((x - BarBg.AbsolutePosition.X) / math.max(1, BarBg.AbsoluteSize.X), 0, 1)
		local raw = minVal + rel * (maxVal - minVal)
		local stepped = math.floor((raw / step) + 0.5) * step
		stepped = math.clamp(math.floor(stepped * 100 + 0.5) / 100, minVal, maxVal)
		local norm = (stepped - minVal) / (maxVal - minVal)
		Fill.Size = UDim2.fromScale(norm, 1)
		ValLbl.Text = tostring(stepped)
		if onChanged then
			onChanged(stepped)
		end
	end

	BarBg.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			updateFromX(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromX(input.Position.X)
		end
	end)
end

-- Helper: Keybind Row
local listeningKeybind = nil
local function CreateKeybind(title, defaultKey, order, onKeyChanged)
	local Row = Make("Frame", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = Theme.Panel,
		BorderSizePixel = 0,
		LayoutOrder = order
	}, Body)
	Corner(Row, 8)
	Stroke(Row)

	Make("TextLabel", {
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -96, 1, 0),
		BackgroundTransparency = 1,
		Text = title,
		TextColor3 = Theme.Text,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left
	}, Row)

	local BindBtn = Make("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(78, 22),
		BackgroundColor3 = Theme.Off,
		BorderSizePixel = 0,
		Text = defaultKey.Name,
		TextColor3 = Theme.Text,
		Font = Enum.Font.GothamMedium,
		TextSize = 11
	}, Row)
	Corner(BindBtn, 6)

	local currentKey = defaultKey

	BindBtn.MouseButton1Click:Connect(function()
		if listeningKeybind == BindBtn then
			listeningKeybind = nil
			BindBtn.Text = currentKey.Name
			BindBtn.BackgroundColor3 = Theme.Off
			return
		end
		listeningKeybind = BindBtn
		BindBtn.Text = "[Press Key]"
		BindBtn.BackgroundColor3 = Theme.Accent
	end)

	UserInputService.InputBegan:Connect(function(input, processed)
		if listeningKeybind == BindBtn and input.UserInputType == Enum.UserInputType.Keyboard then
			listeningKeybind = nil
			currentKey = input.KeyCode
			BindBtn.Text = currentKey.Name
			BindBtn.BackgroundColor3 = Theme.Off
			if onKeyChanged then
				onKeyChanged(currentKey)
			end
		end
	end)
end

-- Controls
local AimToggle = CreateToggle("Aim Toggle", State.Enabled, 1, function(val)
	SetState("Enabled", val)
	if not val then
		SetState("TargetLock", false)
	end
	RefreshFOV()
end)

local LockToggle = CreateToggle("Target Lock", State.TargetLock, 2, function(val)
	SetState("TargetLock", val)
	RefreshFOV()
end)

CreateSlider("FOV Radius", 30, 400, State.FOV, 5, 3, function(val)
	SetState("FOV", val)
	RefreshFOV()
end)

CreateSlider("Smoothness", 0, 0.95, State.Smoothness, 0.05, 4, function(val)
	SetState("Smoothness", val)
end)

CreateKeybind("Aim Keybind", State.AimKey, 5, function(key)
	SetState("AimKey", key)
end)

CreateKeybind("Lock Keybind", State.LockKey, 6, function(key)
	SetState("LockKey", key)
end)

-- Window visibility toggle
HideBtn.MouseButton1Click:Connect(function()
	Window.Visible = false
end)

-- Global keybind handler
UserInputService.InputBegan:Connect(function(input, processed)
	if processed or listeningKeybind then
		return
	end
	if input.KeyCode == State.MenuKey then
		Window.Visible = not Window.Visible
	elseif input.KeyCode == State.AimKey then
		AimToggle.Set(not AimToggle.Get(), true)
	elseif input.KeyCode == State.LockKey then
		if State.Enabled then
			LockToggle.Set(not LockToggle.Get(), true)
		end
	end
end)

-- Example Test Loop (targets nearest character HRP within FOV on screen)
local lockedCharacter = nil

local function GetBestTarget()
	local cam = workspace.CurrentCamera
	if not cam then
		return nil
	end
	local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)

	-- Keep locked target if Target Lock is active and target is still valid
	if State.TargetLock and lockedCharacter and lockedCharacter.Parent then
		local hum = lockedCharacter:FindFirstChildOfClass("Humanoid")
		local hrp = lockedCharacter:FindFirstChild("HumanoidRootPart")
		if hum and hum.Health > 0 and hrp then
			return hrp
		end
	end
	lockedCharacter = nil

	local bestHrp, bestDist = nil, State.FOV
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= Player and plr.Character then
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
			if hum and hum.Health > 0 and hrp then
				local screenPos, onScreen = cam:WorldToViewportPoint(hrp.Position)
				if onScreen and screenPos.Z > 0 then
					local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
					if dist <= bestDist then
						bestDist = dist
						bestHrp = hrp
						lockedCharacter = plr.Character
					end
				end
			end
		end
	end
	return bestHrp
end

RunService.RenderStepped:Connect(function(dt)
	if not State.Enabled then
		lockedCharacter = nil
		return
	end
	local cam = workspace.CurrentCamera
	local targetHrp = GetBestTarget()
	if cam and targetHrp then
		local desired = CFrame.lookAt(cam.CFrame.Position, targetHrp.Position)
		-- Smoothness: 0 = snap, 0.95 = smooth glide
		local alpha = State.Smoothness <= 0 and 1 or (1 - math.pow(State.Smoothness, math.clamp(dt, 0.001, 0.1) * 60))
		cam.CFrame = cam.CFrame:Lerp(desired, alpha)
	end
end)

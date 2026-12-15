local Environment = getgenv and getgenv() or _G
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Player = Players.LocalPlayer
local Previous = Environment.CloverSuite
local Preferences = Previous and {
	Flags = type(Previous.Flags) == "table" and table.clone(Previous.Flags) or {},
	Slot = Previous.Slot,
	Mode = Previous.Mode,
	SelectedMobs = type(Previous.SelectedMobs) == "table" and table.clone(Previous.SelectedMobs) or nil,
	SelectedBosses = type(Previous.SelectedBosses) == "table" and table.clone(Previous.SelectedBosses) or nil,
	SelectedRush = type(Previous.SelectedRush) == "table" and table.clone(Previous.SelectedRush) or nil,
	SelectedShop = type(Previous.SelectedShop) == "table" and table.clone(Previous.SelectedShop) or nil,
	Visible = Previous.WindowVisible,
	Overlay = Previous.OverlayEnabled,
	Depth = Previous.Depth or Previous.Height,
	LastSeen = type(Previous.LastSeen) == "table" and table.clone(Previous.LastSeen) or nil,
	SwitchDelay = Previous.SwitchDelay,
	AttackDelay = Previous.AttackDelay,
	SkillCooldown = Previous.SkillCooldown,
	SkillInterval = Previous.SkillInterval,
	WatchTimeout = Previous.WatchTimeout,
	TravelSpeed = Previous.TravelSpeed,
	AfkMethod = Previous.AfkMethod,
	RaidName = Previous.RaidName,
	RaidNpcSpot = Previous.RaidNpcSpot,
	RaidCircleSpot = Previous.RaidCircleSpot,
	RushDoorSpot = Previous.RushDoorSpot,
	RaidDepth = Previous.RaidDepth,
	LauncherPos = Previous.LauncherPos,
	SkillInput = Previous.SkillInput,
	StarwellDelay = Previous.StarwellDelay,
	SkillButtons = type(Previous.SkillButtons) == "table" and Previous.SkillButtons or nil
}
if Previous then
	pcall(Previous.Destroy, Previous)
end
local Suite = {
	Version = "2026-12-15.84",
	Flags = {Farm = false, Aura = false, Bosses = false, Skills = false, SmartSwitch = false, Chests = false, Puzzles = true, Hints = true, AntiAfk = true, RaidStart = true, RaidRepeat = true, RushEnter = true, AutoAim = false, Union = false, Shop = false, Broom = true, GroundFight = true, RushSpend = true, Potion = false},
	Slot = "Auto",
	Mode = "Mobs",
	SelectedMobs = {},
	SelectedBosses = {},
	SelectedRush = {},
	SelectedShop = {},
	ShopBlocked = {},
	WorldCache = {},
	NextRushScan = 0,
	EnemyInfo = {},
	Switches = {},
	Controls = {},
	LastSeen = {},
	LastVisit = {},
	SwitchDelay = 3,
	AttackDelay = 0,
	SkillCooldown = 8,
	SkillReady = {},
	NextSkill = 0,
	SkillInterval = 0.06,
	SpamTime = 4,
	SmartWeapons = "All",
	SkillIndex = 1,
	WatchTimeout = 10,
	TravelSpeed = 120,
	FlyHeight = 80,
	CrestCap = 5000,
	PotionLow = 30,
	PotionStop = 85,
	AfkMethod = "Auto",
	RaidName = "Eclipse",
	RaidRuns = 0,
	RaidNextStart = 0,
	LooseEnemies = false,
	BossDebug = false,
	DebugCounts = {},
	SettleUntil = 0,
	NextSmartSwitch = 0,
	SkillInput = "Auto",
	StarwellDelay = 10,
	ChestRange = 300,
	ChestDone = {},
	ChestBusyUntil = 0,
	NextChest = 0,
	IgnoreEnemy = {},
	PuzzleAttempts = {},
	PuzzleNext = {},
	PuzzleBusyUntil = 0,
	PuzzleRange = 400,
	SkillButtons = {},
	AutoButtons = {},
	NextButtonScan = 0,
	WindowVisible = true,
	OverlayEnabled = true,
	Depth = 5,
	RaidDepth = 0,
	AutoAimRange = 80,
	Native = {},
	Connections = {},
	Enemies = {},
	QuestBlocked = {},
	ZoneVisits = {},
	NativeStatus = "Waiting for native systems",
	Status = "Automation off",
	CombatStatus = "Aura off",
	NextLoad = 0,
	NextAttack = 0,
	NextStream = 0,
	Dead = false
}
if Preferences then
	for Key in Suite.Flags do
		if Preferences.Flags[Key] ~= nil then
			Suite.Flags[Key] = Preferences.Flags[Key] == true
		end
	end
	if type(Preferences.Slot) == "string" then
		Suite.Slot = Preferences.Slot
	end
	if Preferences.Mode == "Bosses" or Preferences.Mode == "Quest" or Preferences.Mode == "BossRush" or Preferences.Mode == "Raid" or Preferences.Mode == "Dungeon" or Preferences.Mode == "Abyss" then
		Suite.Mode = Preferences.Mode
	end
	for Index, Pair in {{"SelectedMobs", Preferences.SelectedMobs}, {"SelectedBosses", Preferences.SelectedBosses}, {"SelectedRush", Preferences.SelectedRush}} do
		if type(Pair[2]) == "table" then
			for Id, On in Pair[2] do
				if On == true then
					Suite[Pair[1]][Id] = true
				end
			end
		end
	end
	if Preferences.Overlay == false then
		Suite.OverlayEnabled = false
	end
	if type(Preferences.LastSeen) == "table" then
		for Id, Position in Preferences.LastSeen do
			if typeof(Position) == "Vector3" then
				Suite.LastSeen[Id] = Position
			end
		end
	end
	if type(Preferences.SwitchDelay) == "number" and Preferences.SwitchDelay == Preferences.SwitchDelay then
		Suite.SwitchDelay = math.clamp(Preferences.SwitchDelay, 0, 30)
	end
	if type(Preferences.AttackDelay) == "number" and Preferences.AttackDelay == Preferences.AttackDelay then
		Suite.AttackDelay = math.clamp(Preferences.AttackDelay, 0, 3)
	end
	if type(Preferences.StarwellDelay) == "number" and Preferences.StarwellDelay == Preferences.StarwellDelay then
		Suite.StarwellDelay = math.clamp(Preferences.StarwellDelay, 3, 30)
	end
	if Preferences.SkillInput == "Auto" or Preferences.SkillInput == "Keyboard" or Preferences.SkillInput == "Mobile" or Preferences.SkillInput == "Tap" or Preferences.SkillInput == "Signal" then
		Suite.SkillInput = Preferences.SkillInput
	end
	if type(Preferences.SkillButtons) == "table" then
		Suite.SkillButtons = Preferences.SkillButtons
	end
	if type(Preferences.SkillInterval) == "number" and Preferences.SkillInterval == Preferences.SkillInterval then
		Suite.SkillInterval = math.clamp(Preferences.SkillInterval, 0.05, 1)
	end
	if type(Preferences.RaidName) == "string" and Preferences.RaidName ~= "" then
		Suite.RaidName = Preferences.RaidName
	end
	if type(Preferences.RaidDepth) == "number" and Preferences.RaidDepth == Preferences.RaidDepth then
		Suite.RaidDepth = math.clamp(Preferences.RaidDepth, 0, 20)
	end
	if typeof(Preferences.RushDoorSpot) == "Vector3" then
		Suite.RushDoorSpot = Preferences.RushDoorSpot
	end
	if typeof(Preferences.RaidCircleSpot) == "Vector3" then
		Suite.RaidCircleSpot = Preferences.RaidCircleSpot
	end
	if typeof(Preferences.RaidNpcSpot) == "Vector3" then
		Suite.RaidNpcSpot = Preferences.RaidNpcSpot
	end
	if Preferences.AfkMethod == "Auto" or Preferences.AfkMethod == "Touch" or Preferences.AfkMethod == "Mouse" then
		Suite.AfkMethod = Preferences.AfkMethod
	end
	if type(Preferences.TravelSpeed) == "number" and Preferences.TravelSpeed == Preferences.TravelSpeed then
		Suite.TravelSpeed = math.clamp(Preferences.TravelSpeed, 0, 400)
	end
	if type(Preferences.WatchTimeout) == "number" and Preferences.WatchTimeout == Preferences.WatchTimeout then
		Suite.WatchTimeout = math.clamp(Preferences.WatchTimeout, 0, 60)
	end
	if type(Preferences.SkillCooldown) == "number" and Preferences.SkillCooldown == Preferences.SkillCooldown then
		Suite.SkillCooldown = math.clamp(Preferences.SkillCooldown, 1, 30)
	end
	if type(Preferences.Depth) == "number" and Preferences.Depth == Preferences.Depth then
		Suite.Depth = math.clamp(Preferences.Depth, 1, 50)
	end
end
Environment.CloverSuite = Suite

local AimSlope = 0.35
local AimCosine = 1 / math.sqrt(1 + AimSlope * AimSlope)
local AimSine = AimSlope * AimCosine
local LaunchUp = Vector3.new(0, 1, 0)
local LaunchForward = 3
local VirtualInputManager = game:GetService("VirtualInputManager")
local SkillKeys = {
	{Name = "Z", Code = Enum.KeyCode.Z},
	{Name = "X", Code = Enum.KeyCode.X},
	{Name = "C", Code = Enum.KeyCode.C},
	{Name = "V", Code = Enum.KeyCode.V},
	{Name = "G", Code = Enum.KeyCode.G},
	{Name = "F", Code = Enum.KeyCode.F}
}

-- Sends a key event. Tries VirtualInputManager first, then the executor's keypress/keyrelease.
local function SendKey(Down, Skill)
	local Previous = getthreadidentity and getthreadidentity() or nil
	if setthreadidentity then
		pcall(setthreadidentity, 8)
	end
	local Ok = pcall(function()
		VirtualInputManager:SendKeyEvent(Down, Skill.Code, false, game)
	end)
	if setthreadidentity and Previous then
		pcall(setthreadidentity, Previous)
	end
	if not Ok then
		local Fallback = Down and keypress or keyrelease
		if type(Fallback) == "function" then
			Ok = pcall(Fallback, string.byte(Skill.Name))
		end
	end
	return Ok
end

-- Mobile helpers ------------------------------------------------------------
local function WithIdentity(Callback)
	local Previous = getthreadidentity and getthreadidentity() or nil
	if setthreadidentity then
		pcall(setthreadidentity, 8)
	end
	local Ok, Result = pcall(Callback)
	if setthreadidentity and Previous then
		pcall(setthreadidentity, Previous)
	end
	return Ok and Result ~= false
end

-- Taps a raw screen position with a simulated touch (falls back to a mouse click).
local TouchCounter = 700
local function TapRaw(X, Y)
	TouchCounter += 1
	local Id = TouchCounter
	local Down = WithIdentity(function()
		VirtualInputManager:SendTouchEvent(Id, 0, X, Y)
	end)
	if Down then
		task.delay(0.06, WithIdentity, function()
			VirtualInputManager:SendTouchEvent(Id, 2, X, Y)
		end)
		return true
	end
	Down = WithIdentity(function()
		VirtualInputManager:SendMouseButtonEvent(X, Y, 0, true, game, 0)
	end)
	if Down then
		task.delay(0.06, WithIdentity, function()
			VirtualInputManager:SendMouseButtonEvent(X, Y, 0, false, game, 0)
		end)
	end
	return Down
end

-- Fires a GUI button's own click handlers (only if it has some).
local function FireButton(Object)
	if type(getconnections) ~= "function" or type(firesignal) ~= "function" then
		return false
	end
	for Index, Name in {"Activated", "MouseButton1Click", "MouseButton1Down"} do
		local Ok, Connections = pcall(getconnections, Object[Name])
		if Ok and type(Connections) == "table" and #Connections > 0 then
			local Fired = pcall(firesignal, Object[Name])
			if Name == "MouseButton1Down" then
				pcall(firesignal, Object.MouseButton1Up)
			end
			return Fired
		end
	end
	return false
end

local function EffectivelyVisible(Object)
	if not Object or not Object.Parent then
		return false
	end
	local Current = Object
	while Current and Current:IsA("GuiObject") do
		if not Current.Visible then
			return false
		end
		Current = Current.Parent
	end
	if Current and Current:IsA("LayerCollector") and not Current.Enabled then
		return false
	end
	return Object.AbsoluteSize.X > 0 and Object.AbsoluteSize.Y > 0
end

-- Centre of a GUI object in raw screen pixels (what touch injection expects).
local function RawCenter(Object)
	local Center = Object.AbsolutePosition + Object.AbsoluteSize / 2
	local Inset = Vector2.zero
	local Screen = Object:FindFirstAncestorWhichIsA("ScreenGui")
	local Ignore = false
	if Screen then
		local Ok, Value = pcall(function()
			return Screen.IgnoreGuiInset
		end)
		Ignore = Ok and Value == true
	end
	if not Ignore then
		Inset = GuiService:GetGuiInset()
	end
	return Center.X + Inset.X, Center.Y + Inset.Y
end

local SkillButtonsFile = "CloverAdventure/skillbuttons.json"

local function PredictionVelocity(Target, Profile)
	local Velocity = Target.Root.AssemblyLinearVelocity
	return Profile.Speed and Velocity.Magnitude < math.min(120, Profile.Speed * AimCosine) and Velocity or Vector3.zero
end

local function ProjectileAim(Position, Target, Velocity, Profile)
	local Offset = Target - Position - LaunchUp
	local Distance = Offset:Dot(Offset) - LaunchForward * LaunchForward
	if Distance <= 0 or not Profile.Speed or Profile.Speed <= 0 then
		return nil
	end
	local Coefficient = Velocity:Dot(Velocity) - Profile.Speed * Profile.Speed
	local Linear = 2 * (Offset:Dot(Velocity) - LaunchForward * Profile.Speed)
	local Discriminant = Linear * Linear - 4 * Coefficient * Distance
	if Coefficient >= 0 or Discriminant < 0 then
		return nil
	end
	local Time = 2 * Distance / (math.sqrt(Discriminant) - Linear)
	if Time < 0 or Time * Profile.Speed > Profile.Range + 0.00001 then
		return nil
	end
	local Hit = Target + Velocity * Time
	local Direction = Hit - Position - LaunchUp
	local Horizontal = Vector3.new(Direction.X, 0, Direction.Z).Magnitude
	if Horizontal < 1 or math.abs(Direction.Y) > Horizontal * AimSlope + 0.00001 then
		return nil
	end
	return Hit - LaunchUp
end

function Suite.CloseDialog(Self)
	local Dialog = Self.OwnedDialog
	Self.OwnedDialog = nil
	if Dialog and Dialog.Parent then
		Dialog.Visible = false
	end
end

function Suite.SetDepth(Self, Value)
	if type(Value) ~= "number" or Value ~= Value or math.abs(Value) == math.huge then
		return
	end
	Self.Depth = math.clamp(math.floor(Value * 2 + 0.5) / 2, 1, 50)
	local Control = Self.Controls and Self.Controls.Depth
	if Control and Control:Get() ~= Self.Depth then
		Control:Set(Self.Depth)
	end
end

function Suite.StopMotion(Self, ReturnToSurface)
	local Motion = Self.Motion
	if not Motion then
		return
	end
	Self.Motion = nil
	for Index, Connection in Motion.Connections do
		Connection:Disconnect()
	end
	table.clear(Motion.Connections)
	local SameCharacter = Player.Character == Motion.Character and Motion.Root.Parent and Motion.Humanoid.Parent == Motion.Character
	if ReturnToSurface and SameCharacter and Motion.Humanoid.Health > 0 and not Motion.Root.Anchored and Player:GetAttribute("Warping") ~= true then
		local Exit = Motion.ReturnFrame
		if Motion.LastCombatPosition then
			local Surface = Self:Ground(Motion.LastCombatPosition + Vector3.new(10, 0, 0))
			if Surface then
				Exit = CFrame.new(Surface) * Motion.Upright
			end
		end
		Motion.Root.CFrame = Exit
		Motion.Root.AssemblyLinearVelocity = Vector3.zero
		Motion.Root.AssemblyAngularVelocity = Vector3.zero
	end
	if Motion.Velocity then
		Motion.Velocity:Destroy()
	end
	if Motion.Attachment then
		Motion.Attachment:Destroy()
	end
	for PartObject, CanCollide in Motion.Parts do
		pcall(function()
			if PartObject.CanCollide == false then
				PartObject.CanCollide = CanCollide
			end
		end)
	end
	if Motion.Humanoid.Parent then
		if Motion.Humanoid.AutoRotate == false then
			Motion.Humanoid.AutoRotate = Motion.AutoRotate
		end
		if Motion.Humanoid.PlatformStand == true then
			Motion.Humanoid.PlatformStand = Motion.PlatformStand
		end
		if SameCharacter and Motion.Humanoid.Health > 0 and not Motion.Humanoid.PlatformStand and not Motion.Root.Anchored then
			Motion.Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
	end
end

function Suite.MotionStep(Self)
	local Motion = Self.Motion
	if not Motion then
		return
	end
	if Self.Dead or not Self.Flags.Farm or Player.Character ~= Motion.Character or not Motion.Root.Parent or Motion.Humanoid.Parent ~= Motion.Character or not Motion.Character:IsDescendantOf(workspace) or Motion.Humanoid.Health <= 0 then
		Self:StopMotion(false)
		return
	end
	if Player:GetAttribute("Warping") == true or Player:GetAttribute("InCreation") ~= false then
		Self:StopMotion(false)
		return
	end
	local Held = Self.Native.Kit.isHolding()
	Motion.Velocity.Enabled = not Held
	if Held or Motion.Root.Anchored then
		return
	end
	local Target = Motion.Target
	if Target and not Self:ValidEnemy(Target) then
		Motion.Target = nil
		Target = nil
	end
	local Profile = Motion.Profile
	if Target and Profile and not Self.Paused then
		local Forward = Vector3.new(Target.Root.CFrame.LookVector.X, 0, Target.Root.CFrame.LookVector.Z)
		if Forward.Magnitude > 0.001 then
			Target.Forward = Forward.Unit
		end
		Forward = Target.Forward or Vector3.new(0, 0, -1)
		local Depth = Self.DepthOverride or ((Self.Mode == "Raid") and Self.RaidDepth or Self.Depth)
		-- Big bosses have a high root, so standing "Depth" below it leaves you floating. Use the depth that
		-- puts you on the ground, as far as the weapon can still reach (grimoire aim is computed from it too).
		if Self.Flags.GroundFight and (Self.Mode == "Mobs" or Self.Mode == "Bosses" or Self.Mode == "BossRush") then
			local Clock = os.clock()
			if Clock >= (Motion.GroundAt or 0) then
				Motion.GroundAt = Clock + 0.4
				local Down = Self:Ground(Target.Root.Position)
				Motion.GroundY = Down and Down.Y or nil
			end
			if Motion.GroundY then
				local Needed = Target.Root.Position.Y - Motion.GroundY
				if Needed > Depth then
					Depth = math.min(Needed, math.max(Depth, 4 * Profile.Reach - 1.5))
				end
			end
		end
		local Rise = Depth + 0.6 - LaunchUp.Y
		local Offset = 4 * Profile.Reach
		local Velocity = PredictionVelocity(Target, Profile)
		Motion.Aim = nil
		if Profile.Projectile and Profile.Speed and Profile.Speed > 0 then
			local Earliest = 0.001 / Profile.Speed
			local Latest = Profile.Range / Profile.Speed
			for Index = 1, 2 do
				local Sign = Index == 1 and 1 or -1
				local Rate = Sign * Velocity.Y - AimSine * Profile.Speed
				local Bound = LaunchForward * AimSine - Sign * Rise
				if math.abs(Rate) < 0.00000001 then
					if Bound < 0 then
						Latest = -1
					end
				elseif Rate > 0 then
					Latest = math.min(Latest, Bound / Rate)
				else
					Earliest = math.max(Earliest, Bound / Rate)
				end
			end
			Offset = math.max(math.abs(Rise) / AimSlope, math.sqrt(math.max(0, LaunchForward * LaunchForward - Rise * Rise))) + 0.001
			if Earliest <= Latest then
				local Length = LaunchForward + Profile.Speed * Earliest
				local Vertical = Rise + Velocity.Y * Earliest
				local Along = Velocity:Dot(Forward)
				local Across = Vector3.new(Velocity.X, 0, Velocity.Z) - Forward * Along
				local Squared = Length * Length - Vertical * Vertical - Across:Dot(Across) * Earliest * Earliest
				if Squared >= 0 then
					Offset = Along * Earliest + math.sqrt(Squared) + 0.001
				end
			end
		end
		Motion.LastCombatPosition = Target.Root.Position
		Motion.Position = Target.Root.Position + Forward * Offset - Vector3.new(0, Depth, 0)
		Motion.Upright = CFrame.lookAt(Vector3.zero, -Forward)
		if Profile.Projectile then
			Motion.Aim = ProjectileAim(Motion.Position, Target.Root.Position + Vector3.new(0, 0.6, 0), Velocity, Profile)
		end
	end
	for PartObject in Motion.Parts do
		if PartObject.CanCollide then
			PartObject.CanCollide = false
		end
	end
	Motion.Humanoid.AutoRotate = false
	Motion.Humanoid.PlatformStand = ((Self.Mode == "Raid") and Self.RaidDepth or Self.Depth) > 1.5
	Motion.Root.AssemblyLinearVelocity = Vector3.zero
	Motion.Root.AssemblyAngularVelocity = Vector3.zero
	if (not Target or Self.Paused) and Motion.Root.CFrame.UpVector.Y > 0.999 then
		Motion.Upright = Motion.Root.CFrame.Rotation
	end
	local Place = Motion.Position
	local Gap = Place - Motion.Root.Position
	if Self.TravelSpeed > 0 and Gap.Magnitude > 80 then
		local Now = os.clock()
		local Dt = math.clamp(Now - (Motion.LastGlide or Now), 0, 0.1)
		if not Motion.Gliding then
			Self:DebugLog(string.format("glide start: %.0f studs at %d studs/sec", Gap.Magnitude, Self.TravelSpeed))
		end
		Motion.LastGlide = Now
		-- Ride the broom while gliding so it looks like flying (the weapon comes back when we arrive).
		-- Inside dungeons, raids and the Abyss the rooms are small and the game pulls you back when you leave them,
		-- so there is no broom and no high cruise there; the glide stays at ground level.
		local Indoor = Self.Mode == "Abyss" or Self.Mode == "Dungeon" or Self.Mode == "Raid" or Self.Mode == "BossRush"
		if Self.Flags.Broom and not Indoor and Self.NativeReady and Player:GetAttribute("Slot") ~= "Broom" and Now >= (Self.NextBroom or 0) then
			Self.NextBroom = Now + 1.5
			local Held = Player:GetAttribute("Slot")
			if type(Held) == "string" and Held ~= "Broom" and Held ~= "" then
				Self.PrevSlot = Held
			end
			pcall(Self.Native.Combat.selectSlot, "Broom")
			Motion.BroomReadyAt = Now + 1
		end
		local Here = Motion.Root.Position
		local Step = Self.TravelSpeed * Dt
		if Motion.BroomReadyAt and Now < Motion.BroomReadyAt then
			Step = 0 -- wait one second after equipping the broom before flying off
		end
		if Self.FlyHeight > 0 and not Indoor then
			-- Climb straight up to a cruise height, fly level over the walls, then drop onto the target.
			if not Motion.Gliding or not Motion.CruiseY then
				Motion.CruiseY = math.max(Here.Y, Place.Y) + Self.FlyHeight
			end
			local Across = Vector3.new(Place.X - Here.X, 0, Place.Z - Here.Z).Magnitude
			local Goal
			if Across > 20 then
				if Here.Y < Motion.CruiseY - 2 then
					Goal = Vector3.new(Here.X, Motion.CruiseY, Here.Z)
				else
					Goal = Vector3.new(Place.X, Motion.CruiseY, Place.Z)
				end
			else
				Goal = Place
			end
			local Way = Goal - Here
			Place = Here + (Way.Magnitude > 0.001 and Way.Unit * math.min(Step, Way.Magnitude) or Vector3.zero)
		else
			Place = Here + Gap.Unit * math.min(Step, Gap.Magnitude)
		end
		-- Face the way we are flying (keep the last heading while climbing straight up).
		local Heading = Vector3.new(Place.X - Here.X, 0, Place.Z - Here.Z)
		if Heading.Magnitude > 0.01 then
			Motion.GlideFace = Heading.Unit
		elseif not Motion.GlideFace then
			local Toward = Vector3.new(Gap.X, 0, Gap.Z)
			Motion.GlideFace = Toward.Magnitude > 0.01 and Toward.Unit or Vector3.new(0, 0, -1)
		end
		Motion.Gliding = true
	else
		Motion.LastGlide = nil
		Motion.CruiseY = nil
		if Motion.Gliding then
			Motion.Gliding = false
			Self.SettleUntil = os.clock() + 1
			Self.NextScout = math.max(Self.NextScout or 0, os.clock() + Self.SwitchDelay)
			Self:DebugLog("glide end: arrived")
			-- Get off the broom right away: land and take the weapon back.
			if Self.Flags.Broom and Self.NativeReady then
				Self.NextEquip = 0
				pcall(Self.Native.Combat.land)
				Self:DebugLog("glide end: landing, slot " .. tostring(Player:GetAttribute("Slot")) .. ", flying " .. tostring(Player:GetAttribute("Flying")) .. ", height above boss " .. string.format("%.1f", Motion.Root.Position.Y - (Motion.Target and Motion.Target.Root.Position.Y or Motion.Root.Position.Y)))
			end
		end
	end
	if Motion.Gliding and Motion.GlideFace then
		Motion.Root.CFrame = CFrame.lookAt(Place, Place + Motion.GlideFace)
	else
		Motion.GlideFace = nil
		Motion.Root.CFrame = CFrame.new(Place) * Motion.Upright
	end
end

function Suite.EnsureMotion(Self)
	if Self.Motion then
		if Self.Motion.Character == Self.Character and Self.Motion.Root == Self.Root and Self.Motion.Humanoid == Self.Humanoid then
			return true
		end
		Self:StopMotion(false)
	end
	if not Self.Flags.Farm or not Self.Root or not Self.Humanoid or Self.Root.Anchored or Self.Humanoid.Health <= 0 then
		return false
	end
	local Direction = Vector3.new(Self.Root.CFrame.LookVector.X, 0, Self.Root.CFrame.LookVector.Z)
	local Upright = Direction.Magnitude > 0.001 and CFrame.lookAt(Vector3.zero, Direction) or CFrame.new()
	local Motion = {
		Character = Self.Character,
		Root = Self.Root,
		Humanoid = Self.Humanoid,
		AutoRotate = Self.Humanoid.AutoRotate,
		PlatformStand = Self.Humanoid.PlatformStand,
		ReturnFrame = CFrame.new(Self.Root.Position) * Upright,
		Upright = Upright,
		Position = Self.Root.Position,
		Connections = {},
		Parts = {}
	}
	Self.Motion = Motion
	local function Register(Object)
		if Object:IsA("BasePart") and Motion.Parts[Object] == nil then
			Motion.Parts[Object] = Object.CanCollide
			Object.CanCollide = false
		end
	end
	for Index, Object in Motion.Character:GetDescendants() do
		Register(Object)
	end
	table.insert(Motion.Connections, Motion.Character.DescendantAdded:Connect(Register))
	table.insert(Motion.Connections, Motion.Character.DescendantRemoving:Connect(function(Object)
		local CanCollide = Motion.Parts[Object]
		if CanCollide ~= nil then
			if Object.CanCollide == false then
				Object.CanCollide = CanCollide
			end
			Motion.Parts[Object] = nil
		end
	end))
	local Attachment = Instance.new("Attachment")
	Attachment.Name = "CloverFarmAttachment"
	Attachment.Parent = Motion.Root
	Motion.Attachment = Attachment
	local Velocity = Instance.new("LinearVelocity")
	Velocity.Name = "CloverFarmFloat"
	Velocity.Attachment0 = Attachment
	Velocity.RelativeTo = Enum.ActuatorRelativeTo.World
	Velocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	Velocity.ForceLimitsEnabled = true
	Velocity.MaxForce = 100000000
	Velocity.VectorVelocity = Vector3.zero
	Velocity.Parent = Motion.Root
	Motion.Velocity = Velocity
	table.insert(Motion.Connections, RunService.PreSimulation:Connect(function()
		Self:MotionStep()
	end))
	Self:MotionStep()
	return true
end

function Suite.StopFollowing(Self)
	if Self.Motion then
		Self.Motion.Target = nil
		Self.Motion.Profile = nil
		Self.Motion.Aim = nil
	end
end

function Suite.CancelWork(Self)
	Self:StopMotion(true)
	Self.Run = nil
	Self.SW = nil
	Self.Watch = nil
	Self.DepthOverride = nil
	Self.FightRecord = nil
	Self.RaidStarting = nil
	Self.PendingQuest = nil
	Self.Target = nil
	Self:CloseDialog()
end

function Suite.Set(Self, Key, Value)
	if Key ~= "Aura" and Key ~= "Bosses" and Key ~= "Skills" and Key ~= "SmartSwitch" and Key ~= "Chests" and Key ~= "Puzzles" and Key ~= "Hints" and Key ~= "AntiAfk" and Key ~= "RaidStart" and Key ~= "RaidRepeat" and Key ~= "RushEnter" and Key ~= "AutoAim" and Key ~= "Union" and Key ~= "Shop" and Key ~= "Broom" and Key ~= "GroundFight" and Key ~= "RushSpend" and Key ~= "Potion" then
		return
	end
	Self.Flags[Key] = Value == true
end

function Suite.RefreshSwitches(Self)
	for Mode, Control in Self.Switches do
		Control:Set(Self.Flags.Farm and Self.Mode == Mode, true)
	end
end

function Suite.Activate(Self, Mode, On)
	if Self.Dead then
		return
	end
	if On then
		if Self.Mode ~= Mode or not Self.Flags.Farm then
			Self.Target = nil
			Self.PendingQuest = nil
			Self.SW = nil
			Self:StopFollowing()
			Self:CloseDialog()
		end
		Self.Mode = Mode
		Self.Flags.Farm = true
	elseif Self.Mode == Mode and Self.Flags.Farm then
		Self.Flags.Farm = false
		Self:CancelWork()
	end
	Self:RefreshSwitches()
end

function Suite.Destroy(Self)
	if Self.Dead then
		return
	end
	Self.Dead = true
	Self:CancelWork()
	for Index, Connection in Self.Connections do
		Connection:Disconnect()
	end
	table.clear(Self.Connections)
	if Self.EnemyConnections then
		for Index, Connection in Self.EnemyConnections do
			Connection:Disconnect()
		end
		table.clear(Self.EnemyConnections)
	end
	for Model, Record in Self.Enemies do
		for Index, Connection in Record.Connections do
			Connection:Disconnect()
		end
		table.clear(Record.Connections)
	end
	table.clear(Self.Enemies)
	if Self.AimAdapter and Self.Native.Combat and Self.Native.Combat.aim == Self.AimAdapter then
		Self.Native.Combat.aim = Self.OriginalAim
	end
	Self.Spying = false
	for Index, Connection in Self.SpyConnections or {} do
		Connection:Disconnect()
	end
	if Self.TargetsSaveDirty then
		pcall(Self.SaveKnownTargets, Self)
	end
	if Self.Gui then
		pcall(Self.Gui.Destroy, Self.Gui)
	end
end

function Suite.FindNearestPlayerAim(Self, Origin, Range)
	local BestPos, BestDist
	local MyChar = Player.Character
	for _, Other in Players:GetPlayers() do
		if Other ~= Player then
			local Char = Other.Character
			if Char and Char ~= MyChar and Char:IsDescendantOf(workspace) then
				local Root = Char:FindFirstChild("HumanoidRootPart")
				local Hum = Char:FindFirstChildOfClass("Humanoid")
				if Root and Root:IsA("BasePart") and Hum and Hum.Health > 0 and not Char:FindFirstChildOfClass("ForceField") then
					local Dist = (Root.Position - Origin).Magnitude
					if Dist <= Range and (not BestDist or Dist < BestDist) then
						BestDist = Dist
						BestPos = Root.Position + Vector3.new(0, 0.6, 0)
					end
				end
			end
		end
	end
	return BestPos
end

function Suite.LoadNative(Self)
	if Self.NativeReady or os.clock() < Self.NextLoad then
		return
	end
	Self.NextLoad = os.clock() + 2
	Player = Players.LocalPlayer
	local Shared = ReplicatedStorage:FindFirstChild("Shared")
	local Data = Shared and Shared:FindFirstChild("Data")
	local Scripts = Player and Player:FindFirstChildOfClass("PlayerScripts")
	local Client = Scripts and Scripts:FindFirstChild("Client")
	local Controllers = Client and Client:FindFirstChild("Controllers")
	local Effects = Client and Client:FindFirstChild("VFX")
	local M1 = Effects and Effects:FindFirstChild("M1")
	local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local Quest = Remotes and Remotes:FindFirstChild("Quest")
	local Dialog = Remotes and Remotes:FindFirstChild("Dialog")
	if not Data or not Controllers or not Quest or not Dialog then
		return
	end
	local Ready = true
	Self.NativeStatus = "Waiting for native systems"
	for Key, Path in {
		State = {Client, "State"},
		Combat = {Controllers, "CombatController"},
		HubRules = {Client, "HubRules"},
		Kit = {Effects, "Kit"},
		Flight = {Client, "Flight"},
		Tune = {M1, "Tune"},
		Weapons = {Data, "Weapons"},
		Quests = {Data, "Quests"},
		Enemies = {Data, "Enemies"},
		World = {Data, "World"},
		Regions = {Data, "Regions"},
		Styles = {Data, "FightingStyles"},
		Blades = {Data, "AntiMagicBlades"},
		Codes = {Data, "Codes"},
		Realm = {Shared, "Realm"},
		Config = {Shared, "Config"}
	} do
		if not Self.Native[Key] then
			local Object = Path[1] and Path[1]:FindFirstChild(Path[2])
			if Object and Object:IsA("ModuleScript") then
				local Success, Result = pcall(require, Object)
				if Self.Dead then
					return
				end
				if Success and type(Result) == "table" then
					Self.Native[Key] = Result
				else
					Self.NativeStatus = Key .. ": " .. string.sub(tostring(Result), 1, 120)
				end
			end
		end
		if not Self.Native[Key] and Key ~= "Codes" then
			Ready = false
		end
	end
	if not Ready then
		return
	end
	local Combat = Self.Native.Combat
	Self.OriginalAim = Combat.aim
	Self.AimAdapter = function(...)
		if not Self.Dead and Self.AttackThread == coroutine.running() and Self.AttackAim then
			return Self.AttackAim
		end
		if not Self.Dead and Self.SkillAim and os.clock() < (Self.SkillAimUntil or 0) then
			return Self.SkillAim
		end
		if not Self.Dead and Self.Flags.AutoAim then
			local Root = Self.Root
			if Root and Root.Parent then
				-- Dungeon, raid and Boss Rush enemies are not in the game's normal enemy list, so accept any enemy
				-- model here, and scan the world for them when none is tracked yet.
				local Range = Self.AutoAimRange
				if Player:GetAttribute("Dungeon") ~= nil then
					Range = math.max(Range, 250)
				end
				local Loose = Self.LooseEnemies
				Self.LooseEnemies = true
				local Record = Self:FindAnyEnemy(Root.Position, Range, false)
				if not Record then
					Self:ScanOutsideEnemies()
					Record = Self:FindAnyEnemy(Root.Position, Range, false)
				end
				Self.LooseEnemies = Loose
				if Record and Record.Root and Record.Root.Parent then
					return Record.Root.Position + Vector3.new(0, 0.6, 0)
				end
				local PlayerAim = Self:FindNearestPlayerAim(Root.Position, Range)
				if PlayerAim then
					return PlayerAim
				end
			end
		end
		return Self.OriginalAim(...)
	end
	Combat.aim = Self.AimAdapter
	Self.QuestRemote = Quest
	table.insert(Self.Connections, Dialog.OnClientEvent:Connect(function(Kind, City)
		if Kind == "Envoy" and type(City) == "string" then
			Self.EnvoyCity = City
		end
		local Pending = Self.PendingQuest
		if Pending and Pending.Kind == "Accept" and Kind == "Quest" and City == Pending.Quest.city then
			Pending.Authorized = true
		end
	end))
	table.insert(Self.Connections, Self.Native.State.changed:Connect(function()
		Self.Target = nil
	end))
	Self.NativeStatus = "Native combat and quest systems ready"
	Self.NativeReady = true
end

function Suite.TrackEnemy(Self, Model)
	if not Model:IsA("Model") or Self.Enemies[Model] then
		return
	end
	local Record = {Model = Model, Home = Model.Parent, Connections = {}}
	Self.Enemies[Model] = Record
	local function Refresh()
		Record.Id = Model:GetAttribute("EnemyId")
		Record.Root = Model:FindFirstChild("HumanoidRootPart")
		Record.Humanoid = Model:FindFirstChildOfClass("Humanoid")
	end
	Refresh()
	table.insert(Record.Connections, Model.ChildAdded:Connect(Refresh))
	table.insert(Record.Connections, Model.ChildRemoved:Connect(Refresh))
	table.insert(Record.Connections, Model:GetAttributeChangedSignal("EnemyId"):Connect(Refresh))
	table.insert(Record.Connections, Model.AncestryChanged:Connect(function()
		if Model.Parent ~= Record.Home then
			for Index, Connection in Record.Connections do
				Connection:Disconnect()
			end
			table.clear(Record.Connections)
			Self.Enemies[Model] = nil
			Self.IgnoreEnemy[Record] = nil
			if Self.Target == Record then
				Self.Target = nil
			end
		end
	end))
end

function Suite.TrackWorld(Self)
	local Folder = workspace:FindFirstChild("Enemies")
	if Folder == Self.EnemyFolder then
		return
	end
	if Self.EnemyConnections then
		for Index, Connection in Self.EnemyConnections do
			Connection:Disconnect()
		end
		table.clear(Self.EnemyConnections)
	end
	for Model, Record in Self.Enemies do
		for Index, Connection in Record.Connections do
			Connection:Disconnect()
		end
		table.clear(Record.Connections)
	end
	table.clear(Self.Enemies)
	Self.EnemyFolder = Folder
	if not Folder then
		return
	end
	Self.EnemyConnections = {}
	for Index, Model in Folder:GetChildren() do
		Self:TrackEnemy(Model)
	end
	table.insert(Self.EnemyConnections, Folder.ChildAdded:Connect(function(Model)
		Self:TrackEnemy(Model)
	end))
end

function Suite.ValidEnemy(Self, Record, EnemyId)
	if not Record or not Record.Root or not Record.Humanoid or Record.Model.Parent ~= Record.Home then
		return false
	end
	if not Record.Root:IsA("BasePart") or Record.Humanoid.Health <= 0 or type(Record.Id) ~= "string" then
		return false
	end
	if EnemyId and Record.Id ~= EnemyId then
		return false
	end
	if Record.Model:GetAttribute("TrainingDummy") == true or Record.Model:GetAttribute("Immortal") == true or Record.Model:FindFirstChildOfClass("ForceField") then
		return false
	end
	local Protection = Record.Model:GetAttribute("Untouchable")
	if type(Protection) == "number" and math.abs(Protection) < math.huge and Protection > workspace:GetServerTimeNow() then
		return false
	end
	return Self.LooseEnemies == true or Self.Native.Enemies.get(Record.Id) ~= nil
end

function Suite.Sight(Self, Root, Target, Position)
	local Parameters = RaycastParams.new()
	Parameters.FilterType = Enum.RaycastFilterType.Exclude
	local Excluded = {Self.Character, Target.Model}
	local Effects = workspace:FindFirstChild("ClientFX")
	if Effects then
		table.insert(Excluded, Effects)
	end
	Parameters.FilterDescendantsInstances = Excluded
	Parameters.RespectCanCollide = true
	Parameters.IgnoreWater = true
	local Origin = Root.Position + Vector3.new(0, 0.8, 0)
	return workspace:Raycast(Origin, Position - Origin, Parameters) == nil
end

function Suite.EnsureWeapon(Self, Profile)
	local Current = Self.Native.State.slot
	if Self.Flags.Broom and Current == "Broom" and Self.Motion and Self.Motion.Gliding then
		return true
	end
	local Desired = Self.Slot
	if Self.Flags.SmartSwitch then
		Desired = Self:SmartSlot(Profile, Current)
	elseif Desired == "Auto" then
		if Current == "Melee" or Current == "Sword" or Current == "Grimoire" then
			return true
		end
		Desired = Profile.equipped and Profile.equipped.sword and "Sword" or "Melee"
	end
	if Desired == "Sword" and not (Profile.equipped and Profile.equipped.sword) then
		Self.CombatStatus = "Equip or buy a sword, or select Auto/Melee"
		return false
	end
	if Desired == "Grimoire" and not Profile.grimoire then
		Self.CombatStatus = "Obtain a grimoire, or select Auto/Melee"
		return false
	end
	if Current ~= Desired then
		if os.clock() >= (Self.NextEquip or 0) then
			Self.NextEquip = os.clock() + 1
			Self.Native.Combat.selectSlot(Desired)
		end
		return false
	end
	return true
end

function Suite.AttackProfile(Self)
	local Native = Self.Native
	if not Self.NativeReady then
		return nil
	end
	local Weapon = Native.Weapons.get(Native.State.currentWeaponId())
	if not Weapon then
		return nil
	end
	local Form = Native.Weapons.armourForm(Weapon.id, Player:GetAttribute("Buff"))
	local Style = Native.Styles.m1(Weapon.id)
	local Blade = Native.Blades.m1For(Player, Weapon, Player:GetAttribute("SwordSummoned") == true)
	local Bolt = Weapon.kind == "Grimoire" and Weapon.blade == nil and Form == nil
	local Slash = Blade and Blade.kind == "slash"
	local Reach = Blade and Blade.reach or Style and Style.reach or (Weapon.kind == "Sword" or Weapon.blade or Form == "blade" or Form == "claw") and 1.3 or Form == "fist" and (Native.Weapons.armourReach(Player:GetAttribute("Buff")) or 1.45) or Form == "thunder" and 1.2 or 1
	local Cooldown = Bolt and Native.Config.BOLT_COOLDOWN or Form == "thunder" and 0.22 or Form == "claw" and 0.3 or Blade and Blade.cooldown or Style and Style.cooldown or Native.Config.M1_COOLDOWN
	local Range, Speed
	if Bolt then
		local Tune = Native.Tune.bolt
		Range = (Tune and Tune.range or 85) * Native.Config.PROJECTILE_RANGE
		Speed = Tune and Tune.speed or 150
	elseif Slash then
		Range = Blade.range * Native.Config.PROJECTILE_RANGE
		Speed = Blade.speed
	else
		Range = 10 * Reach
	end
	return {Reach = Reach, Range = Range, Cooldown = math.max(0.1, Cooldown), Projectile = Bolt or Slash, Speed = Speed}
end

function Suite.InReach(Self, Record, Root, Profile)
	local Offset = Record.Root.Position - Root.Position
	if Self.Flags.Farm and Self.Motion and Self.Motion.Target == Record and Profile.Projectile then
		return Self.Motion.Aim ~= nil
	end
	if Offset.Magnitude > Profile.Range + (Profile.Projectile and LaunchForward + LaunchUp.Magnitude or 0) then
		return false
	end
	if Self.Flags.Farm and Self.Motion and Self.Motion.Target == Record then
		return true
	end
	if Profile.Projectile then
		local Aim = ProjectileAim(Root.Position, Record.Root.Position + Vector3.new(0, 0.6, 0), PredictionVelocity(Record, Profile), Profile)
		return Aim ~= nil and Self:Sight(Root, Record, Aim + LaunchUp)
	end
	if math.abs(Offset.Y) > 4 * Profile.Reach then
		return false
	end
	return Self:Sight(Root, Record, Record.Root.Position + Vector3.new(0, 0.6, 0))
end

function Suite.FindEnemy(Self, Root, Profile, EnemyId)
	local Best, Cost
	for Model, Record in Self.Enemies do
		if Self:ValidEnemy(Record, EnemyId) then
			local Distance = (Record.Root.Position - Root.Position).Magnitude
			if (EnemyId ~= nil or Self:InReach(Record, Root, Profile)) and (not Cost or Distance < Cost) then
				Best = Record
				Cost = Distance
			end
		end
	end
	return Best
end

function Suite.Attack(Self, Record, Root, Profile)
	if not Self:ValidEnemy(Record) then
		return false
	end
	if not Self:InReach(Record, Root, Profile) then
		Self.CombatStatus = Profile.Projectile and "Depth or target motion is outside native projectile limits" or "Selected depth is outside native weapon reach"
		return false
	end
	if os.clock() < Self.NextAttack then
		return false
	end
	if Self.Native.Combat.busy() or Player:GetAttribute("SummonLock") == true then
		return false
	end
	local Aim = Record.Root.Position + Vector3.new(0, 0.6, 0)
	if Profile.Projectile then
		if Self.Flags.Farm and Self.Motion and Self.Motion.Target == Record then
			Aim = Self.Motion.Aim
		else
			Aim = ProjectileAim(Root.Position, Aim, PredictionVelocity(Record, Profile), Profile)
		end
		if not Aim then
			Self.CombatStatus = "No native projectile path to the target"
			return false
		end
	end
	Self.AttackThread = coroutine.running()
	Self.AttackAim = Aim
	local Success, Result = pcall(Self.Native.Combat.m1)
	Self.AttackAim = nil
	Self.AttackThread = nil
	Self.NextAttack = os.clock() + Profile.Cooldown + Self.AttackDelay
	Self.CombatStatus = Success and "Attacking " .. Record.Model.Name or "Combat error: " .. string.sub(tostring(Result), 1, 100)
	return Success
end

-- Auto skills / smart weapon switching -------------------------------------
function Suite.SlotAvailable(Self, Profile, Slot)
	if Self.SmartBad and os.clock() < (Self.SmartBad[Slot] or 0) then
		return false
	end
	if Slot == "Sword" then
		return (Profile.equipped and Profile.equipped.sword) and true or false
	elseif Slot == "Grimoire" then
		return Profile.grimoire and true or false
	end
	return Slot == "Melee"
end

-- Which input method skills use: "Keyboard", or "Mobile" / "Tap" / "Signal" (on-screen buttons).
function Suite.InputMode(Self)
	local Choice = Self.SkillInput
	if Choice == "Auto" or Choice == nil then
		return (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled) and "Mobile" or "Keyboard"
	end
	return Choice
end

-- Finds visible buttons whose name or text is the skill key (Z, "SkillZ", "Z_Skill" ...).
function Suite.ScanSkillButtons(Self)
	if os.clock() < (Self.NextButtonScan or 0) then
		return
	end
	Self.NextButtonScan = os.clock() + 6
	local Found = {}
	local PlayerGui = Player:FindFirstChildOfClass("PlayerGui")
	if PlayerGui then
		for Index, Object in PlayerGui:GetDescendants() do
			if Object:IsA("GuiButton") then
				local Labels = {Object.Name}
				if Object:IsA("TextButton") then
					table.insert(Labels, Object.Text)
				end
				local Child = Object:FindFirstChildWhichIsA("TextLabel", true)
				if Child then
					table.insert(Labels, Child.Text)
				end
				for Position, Label in Labels do
					local Clean = string.upper((string.gsub(tostring(Label), "^%s*(.-)%s*$", "%1")))
					for Order, Skill in SkillKeys do
						local Key = Skill.Name
						if not Found[Key] and (Clean == Key or string.match(Clean, "^SKILL[ _%-]*" .. Key .. "$") or string.match(Clean, "^" .. Key .. "[ _%-]*SKILL$") or string.match(Clean, "^ABILITY[ _%-]*" .. Key .. "$")) and EffectivelyVisible(Object) then
							Found[Key] = Object
						end
					end
				end
			end
		end
	end
	Self.AutoButtons = Found
end

function Suite.ResolveDescriptor(Self, Descriptor)
	local PlayerGui = Player:FindFirstChildOfClass("PlayerGui")
	if not PlayerGui or type(Descriptor.Path) ~= "table" or #Descriptor.Path == 0 then
		return nil
	end
	local Object = PlayerGui
	for Index, Name in Descriptor.Path do
		Object = Object and Object:FindFirstChild(Name)
	end
	if Object and Object:IsA("GuiButton") and EffectivelyVisible(Object) then
		return Object
	end
	return nil
end

-- Where to press a skill on screen: a learned button, or an auto-detected one.
function Suite.SkillTarget(Self, Key, Slot)
	local Map = Self.SkillButtons[Slot] or Self.SkillButtons["*"]
	local Descriptor = Map and Map[Key]
	if Descriptor then
		local Object = Self:ResolveDescriptor(Descriptor)
		if Object then
			local X, Y = RawCenter(Object)
			return {Object = Object, X = X, Y = Y}
		end
		local Camera = workspace.CurrentCamera
		if Camera and type(Descriptor.FX) == "number" and type(Descriptor.FY) == "number" then
			return {X = Descriptor.FX * Camera.ViewportSize.X, Y = Descriptor.FY * Camera.ViewportSize.Y}
		end
		return nil
	end
	Self:ScanSkillButtons()
	local Object = Self.AutoButtons[Key]
	if Object and EffectivelyVisible(Object) then
		local X, Y = RawCenter(Object)
		return {Object = Object, X = X, Y = Y}
	end
	return nil
end

function Suite.SkillUsable(Self, Key, Slot)
	if Self:InputMode() == "Keyboard" then
		return true
	end
	local Map = Self.SkillButtons[Slot] or Self.SkillButtons["*"]
	if Map and Map[Key] then
		return true
	end
	if Slot == Self.Native.State.slot then
		return Self:SkillTarget(Key, Slot) ~= nil
	end
	return false
end

function Suite.PressMobile(Self, Key, Slot, Mode)
	local Target = Self:SkillTarget(Key, Slot)
	if not Target then
		return false
	end
	if Target.Object and Mode ~= "Tap" and FireButton(Target.Object) then
		return true
	end
	if Mode == "Signal" then
		return false
	end
	return TapRaw(Target.X, Target.Y)
end

-- Learn mode: the player taps their on-screen skill buttons in the order Z X C V G F.
function Suite.SaveSkillButtons(Self)
	if Self:ConfigPrepare() then
		local Ok, Text = pcall(HttpService.JSONEncode, HttpService, {Version = 1, Buttons = Self.SkillButtons})
		if Ok then
			pcall(writefile, SkillButtonsFile, Text)
		end
	else
		Environment.CloverSkillButtons = Self.SkillButtons
	end
end

function Suite.LoadSkillButtons(Self)
	if next(Self.SkillButtons) ~= nil then
		return
	end
	local Data
	if Self:ConfigPrepare() then
		local Ok, Exists = pcall(function()
			return isfile(SkillButtonsFile)
		end)
		if Ok and Exists then
			local Read, Text = pcall(readfile, SkillButtonsFile)
			if Read then
				local Done, Decoded = pcall(HttpService.JSONDecode, HttpService, Text)
				if Done and type(Decoded) == "table" then
					Data = Decoded.Buttons
				end
			end
		end
	else
		Data = Environment.CloverSkillButtons
	end
	if type(Data) ~= "table" then
		return
	end
	for Slot, Map in Data do
		if type(Slot) == "string" and type(Map) == "table" then
			local Clean = {}
			for Key, Descriptor in Map do
				if type(Key) == "string" and type(Descriptor) == "table" and type(Descriptor.FX) == "number" and type(Descriptor.FY) == "number" then
					Clean[Key] = Descriptor
				end
			end
			Self.SkillButtons[Slot] = Clean
		end
	end
end

function Suite.ForgetSkillButtons(Self)
	table.clear(Self.SkillButtons)
	Self.AutoButtons = {}
	Self.NextButtonScan = 0
	Self:SaveSkillButtons()
	Self:Notify("Skill buttons", "Forgot all learned skill buttons.", 5, "success")
end

function Suite.StopLearn(Self, Message, Level)
	local Learning = Self.Learning
	if not Learning then
		return
	end
	Self.Learning = nil
	if Learning.Connection then
		Learning.Connection:Disconnect()
	end
	if Self.SetWindowVisible and not Self.Dead then
		Self.SetWindowVisible(true)
	end
	if Message then
		Self:Notify("Skill buttons", Message, 6, Level or "success")
	end
end

function Suite.FinishLearn(Self)
	local Learning = Self.Learning
	if not Learning then
		return
	end
	if Learning.Count > 0 then
		Self.SkillButtons[Learning.Slot] = Learning.Map
		Self.SkillButtons["*"] = Learning.Map
		Self:SaveSkillButtons()
		Self:StopLearn(string.format("Learned %d skill button(s) for %s. Repeat for your other weapons if their buttons are in different places.", Learning.Count, Learning.Slot), "success")
	else
		Self:StopLearn("No taps detected, learning cancelled.", "warn")
	end
end

function Suite.LearnPrompt(Self)
	local Learning = Self.Learning
	local Skill = SkillKeys[Learning.Index]
	Self:Notify("Skill buttons", string.format("Tap your on-screen button for skill %s (weapon: %s). Stop tapping for 8 seconds to finish early.", Skill.Name, Learning.Slot), 7, "warn")
end

function Suite.StartLearn(Self)
	if Self.Learning then
		Self:StopLearn("Learning cancelled.", "warn")
		return
	end
	if not Self.NativeReady then
		Self:Notify("Skill buttons", "The game systems are still loading.", 5, "warn")
		return
	end
	local Slot = Self.Native.State.slot
	if type(Slot) ~= "string" then
		Slot = "*"
	end
	local Learning = {Index = 1, Count = 0, Slot = Slot, Last = os.clock(), Map = {}}
	Self.Learning = Learning
	Learning.Connection = UserInputService.InputBegan:Connect(function(Input)
		Self:LearnTap(Input)
	end)
	table.insert(Self.Connections, Learning.Connection)
	if Self.SetWindowVisible then
		Self.SetWindowVisible(false)
	end
	Self:LearnPrompt()
end

function Suite.LearnTap(Self, Input)
	local Learning = Self.Learning
	if Self.Dead or not Learning then
		return
	end
	if Input.UserInputType ~= Enum.UserInputType.Touch and Input.UserInputType ~= Enum.UserInputType.MouseButton1 then
		return
	end
	local Position = Input.Position
	for Index, Ours in {Self.Launcher} do
		if Ours and Ours.Parent and Ours.Visible then
			local Start, Size = Ours.AbsolutePosition, Ours.AbsoluteSize
			if Position.X >= Start.X and Position.X <= Start.X + Size.X and Position.Y >= Start.Y and Position.Y <= Start.Y + Size.Y then
				return
			end
		end
	end
	local Camera = workspace.CurrentCamera
	local View = Camera and Camera.ViewportSize or Vector2.new(1, 1)
	local Inset = GuiService:GetGuiInset()
	local Descriptor = {
		FX = (Position.X + Inset.X) / math.max(1, View.X),
		FY = (Position.Y + Inset.Y) / math.max(1, View.Y)
	}
	local PlayerGui = Player:FindFirstChildOfClass("PlayerGui")
	if PlayerGui then
		local Ok, List = pcall(PlayerGui.GetGuiObjectsAtPosition, PlayerGui, Position.X, Position.Y)
		if Ok and type(List) == "table" then
			for Index, Object in List do
				if Object:IsA("GuiButton") then
					local Path = {}
					local Current = Object
					while Current and Current ~= PlayerGui do
						table.insert(Path, 1, Current.Name)
						Current = Current.Parent
					end
					if Current == PlayerGui then
						Descriptor.Path = Path
					end
					break
				end
			end
		end
	end
	local Skill = SkillKeys[Learning.Index]
	Learning.Map[Skill.Name] = Descriptor
	Learning.Count += 1
	Learning.Index += 1
	Learning.Last = os.clock()
	if Learning.Index > #SkillKeys then
		Self:FinishLearn()
	else
		Self:LearnPrompt()
	end
end

function Suite.LearnCheck(Self)
	local Learning = Self.Learning
	if not Learning then
		return
	end
	local Idle = os.clock() - Learning.Last
	if Learning.Count > 0 and Idle > 8 then
		Self:FinishLearn()
	elseif Learning.Count == 0 and Idle > 25 then
		Self:FinishLearn()
	end
end

-- How many of Z/X/C/V/G/F are (estimated) ready and pressable on a weapon slot.
function Suite.ReadySkills(Self, Slot)
	local Used = Self.SkillReady[Slot]
	local Now, Count = os.clock(), 0
	for Index, Skill in SkillKeys do
		if (not Used or Now >= (Used[Skill.Name] or 0)) and Self:SkillUsable(Skill.Name, Slot) then
			Count += 1
		end
	end
	return Count
end

-- Holds a weapon and spams all of its skills for "SpamTime" seconds, then switches to the next weapon
-- in priority order Grimoire, Sword, Melee that has skills and has rested for the cooldown estimate.
-- A weapon with no skill buttons at all is left immediately.
function Suite.HasSkills(Self, Slot)
	for Index, Skill in SkillKeys do
		if Self:SkillUsable(Skill.Name, Slot) then
			return true
		end
	end
	return false
end

function Suite.SmartSlot(Self, Profile, Current)
	local Order = {"Grimoire", "Sword", "Melee"}
	local Sets = {
		GrimoireSword = {Grimoire = true, Sword = true},
		MeleeGrimoire = {Grimoire = true, Melee = true},
		SwordMelee = {Sword = true, Melee = true}
	}
	local Allowed = Sets[Self.SmartWeapons]
	if Allowed then
		local Filtered = {}
		for Index, Slot in Order do
			if Allowed[Slot] then
				table.insert(Filtered, Slot)
			end
		end
		Order = Filtered
	end
	local Now = os.clock()
	local Choice = Self.SmartChoice
	if Choice and Allowed and not Allowed[Choice] then
		Choice = nil
	end
	if not Choice or not Self:SlotAvailable(Profile, Choice) then
		Choice = nil
		for Index, Slot in Order do
			if Self:SlotAvailable(Profile, Slot) then
				Choice = Slot
				break
			end
		end
		Choice = Choice or (type(Current) == "string" and Current) or "Melee"
		Self.SmartSince = Now
	end
	Self.SmartLeft = Self.SmartLeft or {}
	-- If the game never gives us the chosen weapon, stop waiting for it so attacks are not blocked.
	if Current ~= Choice then
		Self.SmartMismatch = Self.SmartMismatch or Now
		if Now - Self.SmartMismatch > 3 then
			Self.SmartBad = Self.SmartBad or {}
			Self.SmartBad[Choice] = Now + 60
			Self:DebugLog("smart switch: could not equip " .. tostring(Choice) .. ", skipping it for 60s")
			Self.SmartMismatch = nil
			Choice = (type(Current) == "string" and Self:SlotAvailable(Profile, Current)) and Current or "Melee"
			Self.SmartSince = Now
		end
	else
		Self.SmartMismatch = nil
	end
	if Self.Flags.Skills and Now >= Self.NextSmartSwitch and Current == Choice and not Self.Native.Combat.busy() then
		local Spent = Now - (Self.SmartSince or Now) >= (Self.SpamTime or 4)
		if Spent or not Self:HasSkills(Choice) then
			for Index, Slot in Order do
				if Slot ~= Choice and Self:SlotAvailable(Profile, Slot) and Self:HasSkills(Slot) and Now >= (Self.SmartLeft[Slot] or 0) + Self.SkillCooldown then
					Self.SmartLeft[Choice] = Now
					Choice = Slot
					Self.SmartSince = Now
					Self.NextSmartSwitch = Now + 1
					break
				end
			end
		end
	end
	if Current == Choice and not Self.SmartSince then
		Self.SmartSince = Now
	end
	Self.SmartChoice = Choice
	return Choice
end

-- Spams the skills: presses Z X C V G F in rotation, one every "Skill spam delay" seconds,
-- and does not wait for cooldowns (the game ignores a skill that is not ready).
-- Returns true if a skill was pressed this tick.
function Suite.UseSkills(Self, Record, Root, Profile)
	if Self.UnionRunning or not Self.Flags.Skills or not Record then
		return false
	end
	local Now = os.clock()
	if Now < Self.NextSkill then
		return false
	end
	local Slot = Self.Native.State.slot
	if type(Slot) ~= "string" then
		return false
	end
	if Player:GetAttribute("SummonLock") == true then
		return false
	end
	if not Self:ValidEnemy(Record) or not Self:InReach(Record, Root, Profile) then
		return false
	end
	local Mode = Self:InputMode()
	local Used = Self.SkillReady[Slot]
	if not Used then
		Used = {}
		Self.SkillReady[Slot] = Used
	end
	local Count = #SkillKeys
	local AnyUsable = false
	for Step = 0, Count - 1 do
		local Index = (Self.SkillIndex + Step - 1) % Count + 1
		local Skill = SkillKeys[Index]
		if Self:SkillUsable(Skill.Name, Slot) then
			AnyUsable = true
			local Aim = Record.Root.Position + Vector3.new(0, 0.6, 0)
			if Profile.Projectile and Self.Motion and Self.Motion.Target == Record and Self.Motion.Aim then
				Aim = Self.Motion.Aim
			end
			Self.SkillAim = Aim
			Self.SkillAimUntil = Now + 0.4
			local Pressed = true
			if Mode == "Keyboard" then
				task.spawn(SendKey, true, Skill)
				task.delay(0.05, SendKey, false, Skill)
			else
				Pressed = Self:PressMobile(Skill.Name, Slot, Mode)
			end
			if Pressed then
				Self.SkillIndex = Index % Count + 1
				Self.NextSkill = Now + Self.SkillInterval
				-- Only used by Smart weapon switching: remember when each skill was last used.
				if Now >= (Used[Skill.Name] or 0) then
					Used[Skill.Name] = Now + Self.SkillCooldown
				end
				Self.CombatStatus = "Skill " .. Skill.Name .. " (" .. Slot .. ") on " .. Record.Model.Name
				return true
			end
			Self.SkillAimUntil = 0
		end
	end
	if not AnyUsable and os.clock() >= (Self.NextSkillHint or 0) then
		Self.NextSkillHint = os.clock() + 20
		Self:Notify("Skills", "No mobile skill buttons found. In the Combat tab press Learn mobile skill buttons, then tap each skill button.", 8, "warn")
	end
	return false
end

-- Boss Rush (dungeon bosses only) --------------------------------------------
-- A boss counts as a dungeon boss when its model path or attributes mention "dungeon",
-- or when it is NOT a map boss. Map bosses are the ones that have a quest, a spawn zone or a
-- timed spawn spot in the game data. If you pick bosses in the Boss Rush tab, only those count.
function Suite.DungeonSignal(Self, Record)
	local Model = Record.Model
	local Ok, Path = pcall(Model.GetFullName, Model)
	if Ok and string.find(string.lower(Path), "dungeon", 1, true) then
		return true
	end
	for Key, Value in Model:GetAttributes() do
		if string.find(string.lower(tostring(Key) .. " " .. tostring(Value)), "dungeon", 1, true) then
			return true
		end
	end
	return false
end

function Suite.WorldBossSignal(Self, Id)
	local Cached = Self.WorldCache[Id]
	if Cached ~= nil then
		return Cached
	end
	local Native = Self.Native
	local World = false
	pcall(function()
		for Index, Zone in Native.Enemies.zones do
			if Zone.enemy == Id then
				World = true
				return
			end
		end
		for Index, Quest in Native.Quests.all do
			if Quest.enemy == Id then
				World = true
				return
			end
		end
		if Native.Regions.timedSpot(Id) then
			World = true
		end
	end)
	Self.WorldCache[Id] = World
	return World
end

function Suite.FindRushBoss(Self)
	local Chosen = next(Self.SelectedRush) ~= nil
	local Best, Cost
	for Model, Record in Self.Enemies do
		if Self:ValidEnemy(Record) then
			local Allowed = false
			if Chosen then
				Allowed = Self.SelectedRush[Record.Id] == true
			else
				local Definition = Self.Native.Enemies.get(Record.Id)
				Allowed = Definition ~= nil and Self:IsBoss(Definition, Model) and (Self:DungeonSignal(Record) or not Self:WorldBossSignal(Record.Id))
			end
			if Allowed then
				local Distance = (Record.Root.Position - Self.Root.Position).Magnitude
				if not Cost or Distance < Cost then
					Best = Record
					Cost = Distance
				end
			end
		end
	end
	return Best
end

-- Dungeon enemies may not sit in workspace.Enemies, so look for them anywhere (every 3 seconds, only while waiting).
function Suite.ScanOutsideEnemies(Self)
	if os.clock() < Self.NextRushScan then
		return
	end
	Self.NextRushScan = os.clock() + 4
	for Index, Object in workspace:GetDescendants() do
		if Object:IsA("Model") and not Self.Enemies[Object] and type(Object:GetAttribute("EnemyId")) == "string" and Object:FindFirstChildOfClass("Humanoid") and not Players:GetPlayerFromCharacter(Object) then
			Self:TrackEnemy(Object)
		end
	end
end

function Suite.BossRushTick(Self, Profile, AttackProfile)
	Self.PendingQuest = nil
	Self:CloseDialog()
	if Self.Flags.RushEnter then
		return Self:RushAutoTick(Profile, AttackProfile)
	end
	local Record = Self:FindRushBoss()
	if not Record then
		Self:ScanOutsideEnemies()
		Record = Self:FindRushBoss()
	end
	Self.Target = Record
	if not Record then
		Self:StopFollowing()
		Self.RushIdleSince = Self.RushIdleSince or os.clock()
		if os.clock() - Self.RushIdleSince > 3 then
			Self:StopMotion(true)
		end
		Self.Status = next(Self.SelectedRush) ~= nil and "Boss Rush: waiting for a selected dungeon boss" or "Boss Rush: waiting for a dungeon boss (map bosses are ignored)"
		return nil
	end
	Self.RushIdleSince = nil
	Self:RequestStream(Record.Root.Position)
	if not Self:EnsureMotion() then
		Self.Status = "Waiting for character movement control"
		return nil
	end
	Self.Motion.Target = Record
	Self.Motion.Profile = AttackProfile
	Self:MotionStep()
	Self.Status = string.format("Boss Rush: %s / %.1f studs below", Record.Model.Name, Self.Depth)
	return Record
end

-- Dungeon tools: auto chests, auto clear and route record / replay -------------
local ProximityPromptService = game:GetService("ProximityPromptService")
local ChestWords = {"chest", "treasure", "loot", "reward", "crate", "coffer"}

local function PromptPosition(Prompt)
	local Parent = Prompt.Parent
	if not Parent then
		return nil
	end
	if Parent:IsA("BasePart") then
		return Parent.Position
	end
	if Parent:IsA("Attachment") then
		return Parent.WorldPosition
	end
	if Parent:IsA("Model") then
		local Ok, Pivot = pcall(Parent.GetPivot, Parent)
		return Ok and Pivot.Position or nil
	end
	local Part = Parent:FindFirstChildWhichIsA("BasePart", true)
	return Part and Part.Position or nil
end

-- A prompt looks like a chest if its text or a nearby parent's name mentions one.
local function ChestLike(Prompt)
	local Texts = {Prompt.ActionText, Prompt.ObjectText}
	local Current = Prompt.Parent
	for Depth = 1, 4 do
		if Current and Current ~= workspace then
			table.insert(Texts, Current.Name)
			Current = Current.Parent
		end
	end
	for Index, Text in Texts do
		local Lower = string.lower(tostring(Text))
		for Order, Word in ChestWords do
			if string.find(Lower, Word, 1, true) then
				return true
			end
		end
	end
	return false
end

local function FirePrompt(Prompt)
	if type(fireproximityprompt) == "function" then
		local Hold = Prompt.HoldDuration
		Prompt.HoldDuration = 0
		local Ok = pcall(fireproximityprompt, Prompt)
		task.delay(0.4, function()
			if Prompt.Parent then
				Prompt.HoldDuration = Hold
			end
		end)
		if Ok then
			return true
		end
	end
	local Ok = pcall(function()
		Prompt:InputHoldBegin()
	end)
	if Ok then
		task.delay(math.max(0, Prompt.HoldDuration) + 0.05, function()
			if Prompt.Parent then
				pcall(Prompt.InputHoldEnd, Prompt)
			end
		end)
	end
	return Ok
end

-- Moves the character (through the farm motion system when it is active).
function Suite.MoveTo(Self, Position)
	Self.OwnMovePosition = Position
	Self.OwnMoveTime = os.clock()
	if Self.Motion then
		Self.Motion.Position = Position
	end
	if Self.Root then
		Self.Root.CFrame = CFrame.new(Position) * (Self.Motion and Self.Motion.Upright or Self.Root.CFrame.Rotation)
		Self.Root.AssemblyLinearVelocity = Vector3.zero
		Self.Root.AssemblyAngularVelocity = Vector3.zero
	end
end

function Suite.FindChest(Self, Position)
	local Now = os.clock()
	if Now >= (Self.NextChestScan or 0) then
		Self.NextChestScan = Now + 5
		local List = {}
		for Index, Object in workspace:GetDescendants() do
			if Object:IsA("ProximityPrompt") and ChestLike(Object) then
				table.insert(List, Object)
			end
		end
		Self.ChestCache = List
	end
	for Prompt in Self.ChestDone do
		if not Prompt.Parent then
			Self.ChestDone[Prompt] = nil
		end
	end
	local Best, BestPosition, Cost
	for Index, Prompt in Self.ChestCache or {} do
		if Prompt.Parent and Prompt.Enabled and Now - (Self.ChestDone[Prompt] or -100) > 30 then
			local At = PromptPosition(Prompt)
			if At then
				local Distance = (At - Position).Magnitude
				if Distance <= Self.ChestRange and (not Cost or Distance < Cost) then
					Best = Prompt
					BestPosition = At
					Cost = Distance
				end
			end
		end
	end
	return Best, BestPosition
end

-- Returns true while it is busy opening a chest.
function Suite.ChestTick(Self, Root)
	local Now = os.clock()
	if Now < Self.ChestBusyUntil then
		return true
	end
	if Now < Self.NextChest then
		return false
	end
	local Prompt, At = Self:FindChest(Root.Position)
	if not Prompt then
		Self.NextChest = Now + 1.5
		return false
	end
	Self:RequestStream(At)
	Self:MoveTo(At + Vector3.new(0, 3, 0))
	Self.ChestDone[Prompt] = Now
	FirePrompt(Prompt)
	Self.ChestBusyUntil = Now + 1.5
	Self.Status = "Opening " .. tostring(Prompt.Parent and Prompt.Parent.Name or "chest")
	return true
end

function Suite.FindAnyEnemy(Self, Position, Radius, MinionsFirst)
	local Now = os.clock()
	local Best, Cost, BestBoss, BossCost
	for Model, Record in Self.Enemies do
		if Self:ValidEnemy(Record) and (Self.IgnoreEnemy[Record] or 0) < Now then
			local Distance = (Record.Root.Position - Position).Magnitude
			if Distance <= Radius then
				local Boss = false
				if MinionsFirst then
					local Definition = Self.Native.Enemies.get(Record.Id)
					Boss = Definition ~= nil and Self:IsBoss(Definition, Model)
				end
				if Boss then
					if not BossCost or Distance < BossCost then
						BestBoss = Record
						BossCost = Distance
					end
				elseif not Cost or Distance < Cost then
					Best = Record
					Cost = Distance
				end
			end
		end
	end
	return Best or BestBoss
end

-- Auto puzzle prompts: levers, oil, lamps, braziers, doors, altars ... (anything that is not a shop, NPC or exit)

-- Equips and uses a lantern / lamp / torch tool if you have one.
-- Interacts with the nearest untried puzzle prompt. Returns true while busy.
-- Starwell auto farm: enter the dungeon, clear it, leave, repeat --------------
Suite.ScanWords = {"starwell", "dungeon", "raid", "portal", "instance", "queue", "lobby", "party", "teleport"}

function Suite.HasWord(Self, Text, Words)
	local Lower = string.lower(tostring(Text))
	for Index, Word in Words do
		if string.find(Lower, Word, 1, true) then
			return Word
		end
	end
	return nil
end

-- Nearest enabled prompt whose text or nearby parent names contain one of the words.
function Suite.FindKeywordPrompt(Self, Words, Position, Depth)
	local Now = os.clock()
	local Key = table.concat(Words, ",") .. ":" .. tostring(Depth)
	Self.KeywordCaches = Self.KeywordCaches or {}
	local Entry = Self.KeywordCaches[Key]
	if not Entry or Now >= Entry.Expires then
		local List = {}
		for Index, Object in workspace:GetDescendants() do
			if Object:IsA("ProximityPrompt") and not ChestLike(Object) then
				local Texts = {Object.ActionText, Object.ObjectText}
				local Current = Object.Parent
				for Level = 1, Depth or 4 do
					if Current and Current ~= workspace then
						table.insert(Texts, Current.Name)
						Current = Current.Parent
					end
				end
				if Self:HasWord(table.concat(Texts, " "), Words) then
					table.insert(List, Object)
				end
			end
		end
		Entry = {Expires = Now + 3, List = List}
		Self.KeywordCaches[Key] = Entry
	end
	local Best, BestPosition, Cost
	for Index, Prompt in Entry.List do
		if Prompt.Parent and Prompt.Enabled then
			local At = PromptPosition(Prompt)
			if At then
				local Distance = (At - Position).Magnitude
				if not Cost or Distance < Cost then
					Best = Prompt
					BestPosition = At
					Cost = Distance
				end
			end
		end
	end
	return Best, BestPosition
end

function Suite.FindNamedPosition(Self, Word)
	Self.NamedCache = Self.NamedCache or {}
	local Cached = Self.NamedCache[Word]
	if Cached and os.clock() < Cached.Expires then
		return Cached.Position
	end
	local Found = Self:ScanNamedPosition(Word)
	Self.NamedCache[Word] = {Expires = os.clock() + (Found and 30 or 8), Position = Found}
	return Found
end

function Suite.ScanNamedPosition(Self, Word)
	for Index, Object in workspace:GetDescendants() do
		if (Object:IsA("Model") or Object:IsA("BasePart")) and string.find(string.lower(Object.Name), Word, 1, true) then
			if Object:IsA("BasePart") then
				return Object.Position
			end
			local Ok, Pivot = pcall(Object.GetPivot, Object)
			if Ok then
				return Pivot.Position
			end
		end
	end
	return nil
end

-- Clicks the first visible on-screen button whose text is exactly one of the words.
-- Text of a button: its own text, or the text of a label inside it (many game buttons keep the words in a child label).
local function ButtonLabel(Object)
	local Text = ""
	if Object:IsA("TextButton") then
		Text = Object.Text
	end
	if Text == "" then
		local Child = Object:FindFirstChildWhichIsA("TextLabel", true)
		Text = Child and Child.Text or ""
	end
	Text = string.gsub(tostring(Text), "<[^>]+>", "")
	return string.lower(string.match(Text, "^%s*(.-)%s*$") or Text)
end

function Suite.ClickWords(Self, Words)
	local Gui = Player:FindFirstChildOfClass("PlayerGui")
	if not Gui then
		return false
	end
	for Index, Object in Gui:GetDescendants() do
		if Object:IsA("GuiButton") and not (Self.Gui and Object:IsDescendantOf(Self.Gui)) and EffectivelyVisible(Object) then
			local Text = ButtonLabel(Object)
			for Order, Word in Words do
				if Text == Word then
					if not FireButton(Object) then
						local X, Y = RawCenter(Object)
						TapRaw(X, Y)
					end
					return true
				end
			end
		end
	end
	return false
end

-- Compact dungeon report, kept under about 6000 characters so it fits in one chat message.
Suite.ScanModules = {"DungeonEntrances", "Dungeons", "DungeonPlans", "DungeonTypes", "DungeonFoes", "StoryDungeons"}

function Suite.ScanDungeon(Self)
	local Lines, Size = {}, 0
	local function Add(Text)
		Text = string.sub(tostring(Text), 1, 170)
		if Size + #Text > 6000 then
			if Size < 6000 then
				Size = 6000
				table.insert(Lines, "[report cut here to fit one message]")
			end
			return
		end
		Size += #Text + 1
		table.insert(Lines, Text)
	end
	local function Norm(Text)
		return string.lower(string.gsub(tostring(Text), "[^%w]", ""))
	end
	local function Brief(Value)
		if type(Value) == "table" then
			local Names, Count = {}, 0
			for Key in Value do
				Count += 1
				if Count <= 8 then
					table.insert(Names, tostring(Key))
				end
			end
			return "{" .. Count .. ": " .. table.concat(Names, ",") .. (Count > 8 and ",..." or "") .. "}"
		end
		return tostring(Value)
	end
	local function Full(Object)
		local Ok, Name = pcall(Object.GetFullName, Object)
		return Ok and Name or Object.Name
	end
	local Character = Player.Character
	local Root = Character and Character:FindFirstChild("HumanoidRootPart")
	Add("=== Clover scan v" .. tostring(Self.Version) .. " ===")
	if Root then
		Add(string.format("Position %.0f, %.0f, %.0f   Realm %s", Root.Position.X, Root.Position.Y, Root.Position.Z, Self.NativeReady and tostring(Self.Native.Realm.current()) or "?"))
	end
	for Index, Key in {"Dungeon", "WarpName", "WarpId", "WarpTo", "Warping", "InSafeZone"} do
		Add(Key .. " = " .. tostring(Player:GetAttribute(Key)))
	end

	-- 1. what the game's dungeon data says about the Starless Well
	Add("--- dungeon data that mentions starless ---")
	local Shared = ReplicatedStorage:FindFirstChild("Shared")
	local Data = Shared and Shared:FindFirstChild("Data")
	local Matches = 0
	for Index, Name in Self.ScanModules do
		local Module = Data and Data:FindFirstChild(Name)
		if Module and Module:IsA("ModuleScript") then
			local Ok, Result = pcall(require, Module)
			if Ok and type(Result) == "table" then
				Add("[" .. Name .. "] " .. Brief(Result))
				local Seen = {}
				local function Search(Value, Path, Depth)
					if Matches >= 25 or Depth > 6 or Seen[Value] then
						return
					end
					Seen[Value] = true
					for Key, Item in Value do
						local Here = Path .. "." .. tostring(Key)
						local Hit = string.find(Norm(Key), "starless", 1, true) or (type(Item) == "string" and string.find(Norm(Item), "starless", 1, true))
						if Hit then
							Matches += 1
							if type(Item) == "table" then
								Add(Name .. Here .. " = {")
								local Shown = 0
								for Key2, Item2 in Item do
									Shown += 1
									if Shown > 16 then
										Add("   ...")
										break
									end
									Add("   " .. tostring(Key2) .. " = " .. Brief(Item2))
								end
							else
								Add(Name .. Here .. " = " .. Brief(Item))
							end
						elseif type(Item) == "table" then
							Search(Item, Here, Depth + 1)
						end
					end
				end
				Search(Result, "", 0)
			end
		end
	end
	local V2 = Shared and Shared:FindFirstChild("DungeonsV2")
	if V2 and V2:IsA("ModuleScript") then
		local Ok, Result = pcall(require, V2)
		if Ok and type(Result) == "table" then
			Add("[DungeonsV2] " .. Brief(Result))
		end
	end

	-- 2. what is around you
	Add("--- prompts within 100 studs ---")
	local Found = 0
	for Index, Object in workspace:GetDescendants() do
		if Found < 25 and Object:IsA("ProximityPrompt") then
			local At = PromptPosition(Object)
			if At and Root and (At - Root.Position).Magnitude <= 100 then
				Found += 1
				Add(string.format("action=%q object=%q d=%.0f %s", Object.ActionText, Object.ObjectText, (At - Root.Position).Magnitude, Full(Object)))
			end
		end
	end
	Add("--- on-screen text (hints, objectives) ---")
	local Gui = Player:FindFirstChildOfClass("PlayerGui")
	local Shown = 0
	if Gui then
		for Index, Object in Gui:GetDescendants() do
			if Shown < 18 and Object:IsA("TextLabel") and #Object.Text >= 14 and EffectivelyVisible(Object) and not (Self.Gui and Object:IsDescendantOf(Self.Gui)) then
				Shown += 1
				Add(string.sub(Object.Text, 1, 110) .. "   <" .. Object.Parent.Name .. "." .. Object.Name .. ">")
			end
		end
	end
	Add("--- enemies loaded ---")
	local Listed = 0
	for Model, Record in Self.Enemies do
		if Listed < 8 then
			Listed += 1
			Add(Model.Name .. " [" .. tostring(Record.Id) .. "]")
		end
	end
	local Report = table.concat(Lines, "\n")
	print(Report)
	local Clip = setclipboard or toclipboard
	local Copied = false
	if type(Clip) == "function" then
		Copied = pcall(Clip, Report)
	end
	if Self:ConfigPrepare() then
		pcall(writefile, "CloverAdventure/dungeon_scan.txt", Report)
	end
	Self:Notify("Scan", (Copied and "Report copied to your clipboard. Paste it into the chat." or "Report printed to the console (and saved in CloverAdventure/dungeon_scan.txt).") .. " " .. #Lines .. " lines.", 9, "success")
end

-- Remote spy: records what the game sends and receives for the dungeon, so the steps can be copied exactly.
Suite.SpyNames = {"Dungeon", "DungeonV2", "DungeonWarning", "Party", "Raid", "BossRush", "Travel", "Region", "Chest", "Story", "Dialog", "Townsfolk"}
Suite.SpyLog = {}

function Suite.Serialize(Self, Value, Depth)
	Depth = Depth or 0
	local Kind = typeof(Value)
	if Kind == "string" then
		return string.format("%q", string.sub(Value, 1, 60))
	end
	if Kind == "table" then
		if Depth >= 3 then
			return "{...}"
		end
		local Parts, Count = {}, 0
		for Key, Item in Value do
			Count += 1
			if Count > 10 then
				table.insert(Parts, "...")
				break
			end
			table.insert(Parts, tostring(Key) .. "=" .. Self:Serialize(Item, Depth + 1))
		end
		return "{" .. table.concat(Parts, ", ") .. "}"
	end
	if Kind == "Instance" then
		local Ok, Name = pcall(Value.GetFullName, Value)
		return "Instance(" .. (Ok and Name or Value.Name) .. ")"
	end
	return tostring(Value)
end

function Suite.SerializeArgs(Self, ...)
	local Args = table.pack(...)
	local Parts = {}
	for Index = 1, Args.n do
		table.insert(Parts, Self:Serialize(Args[Index]))
	end
	return table.concat(Parts, " | ")
end

function Suite.SpyAdd(Self, Text)
	table.insert(Self.SpyLog, string.sub(string.format("%.1f %s", os.clock() - (Self.SpyBegan or 0), Text), 1, 220))
	if #Self.SpyLog > 400 then
		table.remove(Self.SpyLog, 1)
	end
end

function Suite.SpyHook(Self)
	if Environment.CloverSpyHooked then
		return true
	end
	if type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" then
		return false
	end
	local Wrap = newcclosure or function(Function)
		return Function
	end
	local Ok = pcall(function()
		local Old
		Old = hookmetamethod(game, "__namecall", Wrap(function(Object, ...)
			local Method = getnamecallmethod()
			local Current = Environment.CloverSuite
			if Current and Current.Spying and (Method == "FireServer" or Method == "InvokeServer") then
				local Args = table.pack(...)
				pcall(function()
					if typeof(Object) == "Instance" and Current.SpySet[Object.Name] and Object.Parent and Object.Parent.Name == "Remotes" then
						Current:SpyAdd("-> " .. Object.Name .. ":" .. Method .. "  " .. Current:SerializeArgs(table.unpack(Args, 1, Args.n)))
					end
				end)
			end
			return Old(Object, ...)
		end))
	end)
	if Ok then
		Environment.CloverSpyHooked = true
	end
	return Ok
end

function Suite.SpyStart(Self)
	if Self.Spying then
		return
	end
	Self.Spying = true
	Self.SpyBegan = os.clock()
	Self.SpyConnections = {}
	Self.SpySet = {}
	local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
	for Index, Name in Self.SpyNames do
		Self.SpySet[Name] = true
		local Remote = Remotes and Remotes:FindFirstChild(Name)
		if Remote and Remote:IsA("RemoteEvent") then
			table.insert(Self.SpyConnections, Remote.OnClientEvent:Connect(function(...)
				Self:SpyAdd("<- " .. Name .. "  " .. Self:SerializeArgs(...))
			end))
		end
	end
	-- Every other remote too (potions, items ...), except the noisy combat ones.
	local Quiet = {Damage = true, VFX = true, Familiar = true, ClientFX = true, Profile = true}
	local Known = {}
	for Index, Name in Self.SpyNames do
		Known[Name] = true
	end
	for Index, Remote in (Remotes and Remotes:GetDescendants() or {}) do
		if Remote:IsA("RemoteEvent") and not Quiet[Remote.Name] then
			Self.SpySet[Remote.Name] = true
			if not Known[Remote.Name] then
				Known[Remote.Name] = true
				local Name = Remote.Name
				table.insert(Self.SpyConnections, Remote.OnClientEvent:Connect(function(...)
					Self:SpyAdd("<- " .. Name .. "  " .. Self:SerializeArgs(...))
				end))
			end
		end
	end
	local Humanoid = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
	if Humanoid then
		local LastHealth = 0
		table.insert(Self.SpyConnections, Humanoid.HealthChanged:Connect(function(Health)
			if os.clock() - LastHealth > 0.5 then
				LastHealth = os.clock()
				Self:SpyAdd(string.format("health %.0f / %.0f", Health, Humanoid.MaxHealth))
			end
		end))
	end
	table.insert(Self.SpyConnections, Player.AttributeChanged:Connect(function(Name)
		if Name ~= "Mana" and Name ~= "PlaytimeSecs" and Name ~= "SG_Prestreams" and Name ~= "UnionReadyAt" then
			Self:SpyAdd("attr " .. Name .. " = " .. tostring(Player:GetAttribute(Name)))
		end
	end))
	local Hooked = Self:SpyHook()
	Self:SpyAdd("spy started" .. (Hooked and "" or " (this executor cannot log what the game sends, only what it receives)"))
	Self:Notify("Spy", "Recording. Now enter The Starless Well the normal way, clear a room, then press Copy spy log." .. (Hooked and "" or "\nOutgoing calls cannot be logged here."), 9, Hooked and "success" or "warn")
end

function Suite.SpyStop(Self)
	Self.Spying = false
	for Index, Connection in Self.SpyConnections or {} do
		Connection:Disconnect()
	end
	Self.SpyConnections = {}
end

function Suite.SpyCopy(Self)
	local Log = Self.SpyLog
	if #Log == 0 then
		Self:Notify("Spy", "The log is empty. Press Start, then do the dungeon steps by hand.", 6, "warn")
		return
	end
	local Picked, Size = {}, 0
	for Index = #Log, 1, -1 do
		Size += #Log[Index] + 1
		if Size > 6000 then
			break
		end
		table.insert(Picked, 1, Log[Index])
	end
	local Text = table.concat(Picked, "\n")
	print(Text)
	local Clip = setclipboard or toclipboard
	local Copied = false
	if type(Clip) == "function" then
		Copied = pcall(Clip, Text)
	end
	if Self:ConfigPrepare() then
		pcall(writefile, "CloverAdventure/spy_log.txt", table.concat(Log, "\n"))
	end
	Self:Notify("Spy", (Copied and "Last part of the log copied. Paste it into the chat." or "Log printed to the console (full copy in CloverAdventure/spy_log.txt).") .. " " .. #Picked .. " of " .. #Log .. " lines.", 8, "success")
end

function Suite.SpyClear(Self)
	table.clear(Self.SpyLog)
	Self:Notify("Spy", "Log cleared.", 3, "success")
end

-- Dungeon hints: the dungeon shows tips on screen. Prompts that match the hint words are used first.
Suite.HintWords = {"hint", "tip", "objective", "find", "light", "lantern", "lamp", "torch", "oil", "lever", "switch", "button", "solve", "puzzle", "defeat", "kill", "clear", "open", "collect", "activate", "push", "pull", "place", "fill", "burn", "brazier", "key", "door", "gate", "chasm", "bridge", "statue", "altar", "order", "sequence", "step", "reach"}
Suite.HintStopList = {"the", "and", "with", "from", "that", "this", "your", "you", "for", "all", "are", "into", "then", "need", "must", "can", "will", "have", "use", "when", "them", "they", "each", "some", "more"}

function Suite.ReadHints(Self)
	local Now = os.clock()
	if Now < (Self.NextHintScan or 0) then
		return Self.Hints or {}
	end
	Self.NextHintScan = Now + 1.5
	local List, Seen = {}, {}
	local Gui = Player:FindFirstChildOfClass("PlayerGui")
	if Gui then
		for Index, Object in Gui:GetDescendants() do
			if Object:IsA("TextLabel") and Object.Text ~= "" and EffectivelyVisible(Object) and not (Self.Gui and Object:IsDescendantOf(Self.Gui)) then
				local Text = string.gsub(Object.Text, "<[^>]+>", "")
				Text = string.match(Text, "^%s*(.-)%s*$") or Text
				if #Text >= 14 and #Text <= 220 and not Seen[Text] and string.find(Text, " ", 1, true) and Self:HasWord(Text, Self.HintWords) then
					Seen[Text] = true
					table.insert(List, Text)
					if #List >= 6 then
						break
					end
				end
			end
		end
	end
	local Terms = {}
	for Index, Text in List do
		for Word in string.gmatch(string.lower(Text), "%a%a%a%a+") do
			if not table.find(Self.HintStopList, Word) then
				Terms[Word] = true
				if string.sub(Word, -1) == "s" and #Word > 4 then
					Terms[string.sub(Word, 1, -2)] = true
				end
			end
		end
	end
	Self.Hints = List
	Self.HintTerms = Terms
	return List
end

function Suite.ShowHints(Self)
	Self.NextHintScan = 0
	local Hints = Self:ReadHints()
	if #Hints == 0 then
		Self:Notify("Hints", "No hint text found on screen. Stand inside the dungeon while a hint is showing, then try again.", 7, "warn")
		return
	end
	Self:Notify("Hints", table.concat(Hints, "\n"), 12, "success")
end

-- Finds a named object (a chasm, an altar ...) that a hint talks about.
-- Goes to the place a hint mentions, uses a prompt next to it and the lantern. Returns true while busy.
function Suite.ChooseQuest(Self, Profile)
	local Best
	local CurrentRealm = Self.Native.Realm.current()
	for Index, Quest in Self.Native.Quests.all do
		local Definition = Self.Native.Enemies.get(Quest.enemy)
		local Region = Self.Native.Regions.get(Quest.city)
		local Realm = Region and Region.realm or Self.Native.World.getCity(Quest.city) and CurrentRealm
		local Boss = Definition and Definition.boss == true
		if Definition and Realm == CurrentRealm and Quest.minLevel <= Profile.level and (Self.Flags.Bosses or not Boss) and os.clock() >= (Self.QuestBlocked[Quest.id] or 0) then
			if not Best or Quest.minLevel > Best.minLevel or Quest.minLevel == Best.minLevel and Quest.id < Best.id then
				Best = Quest
			end
		end
	end
	return Best
end

function Suite.Ground(Self, Position)
	local Parameters = RaycastParams.new()
	Parameters.FilterType = Enum.RaycastFilterType.Exclude
	local Excluded = {Self.Character}
	for Index, Name in {"Enemies", "NPCs", "Townsfolk", "RegionNPCs", "ClientFX", "TeacherNpcs", "Familiars"} do
		local Object = workspace:FindFirstChild(Name)
		if Object then
			table.insert(Excluded, Object)
		end
	end
	Parameters.FilterDescendantsInstances = Excluded
	Parameters.RespectCanCollide = true
	Parameters.IgnoreWater = false
	local Origin = Vector3.new(Position.X, math.max(Position.Y + 120, 160), Position.Z)
	local Best, Cost
	local Lift = Self.Humanoid.HipHeight + Self.Root.Size.Y * 0.5
	for Index = 1, 8 do
		local Hit = workspace:Raycast(Origin, Vector3.new(0, -(Origin.Y + 100), 0), Parameters)
		if not Hit then
			break
		end
		if Hit.Material == Enum.Material.Water and not Best then
			return nil
		end
		if Hit.Normal.Y >= 0.55 and Hit.Material ~= Enum.Material.Water then
			local Distance = math.abs(Hit.Position.Y + Lift - Position.Y)
			if not Cost or Distance < Cost then
				Best = Hit.Position + Vector3.new(0, Lift, 0)
				Cost = Distance
			end
			if Distance < 8 then
				return Best
			end
		end
		if Hit.Position.Y >= Origin.Y then
			break
		end
		Origin = Vector3.new(Position.X, Hit.Position.Y - 0.1, Position.Z)
	end
	return Best
end

function Suite.RequestStream(Self, Position)
	if os.clock() < Self.NextStream then
		return
	end
	if Self.Root and (Position - Self.Root.Position).Magnitude < 250 then
		return
	end
	Self.NextStream = os.clock() + 2
	task.spawn(function()
		if not Self.Dead then
			pcall(Player.RequestStreamAroundAsync, Player, Position, 2)
		end
	end)
end

function Suite.Travel(Self, Position, Glide)
	if not Self:EnsureMotion() then
		Self.Status = "Waiting for character movement control"
		return false
	end
	Self:RequestStream(Position)
	local Ground = Self:Ground(Position)
	local Destination = Ground or Position + Vector3.new(0, Self.Humanoid.HipHeight + Self.Root.Size.Y * 0.5, 0)
	Self.Motion.Target = nil
	Self.Motion.Profile = nil
	Self.Motion.Aim = nil
	Self.Motion.Position = Destination
	Self.OwnMovePosition = Destination
	Self.OwnMoveTime = os.clock()
	local Far = (Destination - Self.Root.Position).Magnitude > 200
	if Glide and Self.TravelSpeed > 0 and Far then
		-- MotionStep glides the character to Motion.Position instead of snapping there
		Self:DebugLog(string.format("travel: gliding %.0f studs", (Destination - Self.Root.Position).Magnitude))
	else
		if Far then
			Self.SettleUntil = os.clock() + 1.5
		end
		Self.Root.CFrame = CFrame.new(Destination) * Self.Motion.Upright
		Self.Root.AssemblyLinearVelocity = Vector3.zero
		Self.Root.AssemblyAngularVelocity = Vector3.zero
	end
	if Ground then
		Self.Motion.ReturnFrame = CFrame.new(Destination) * Self.Motion.Upright
	end
	return true
end

function Suite.Giver(Self, Quest)
	local Known = ReplicatedStorage:GetAttribute("NpcSpot_" .. Quest.city .. "_Quest")
	local NearbyPosition, NearbyPrompt, NearbyDistance
	for Index, FolderName in {"NPCs", "RegionNPCs"} do
		local Folder = workspace:FindFirstChild(FolderName)
		if Folder then
			for Position, Model in Folder:GetChildren() do
				if Model:IsA("Model") then
					local Root = Model:FindFirstChild("HumanoidRootPart") or Model.PrimaryPart or Model:FindFirstChildWhichIsA("BasePart", true)
					local Prompt = Model:FindFirstChildWhichIsA("ProximityPrompt", true)
					if Root and Prompt and Prompt.Enabled then
						if Model:GetAttribute("City") == Quest.city and Model:GetAttribute("NPCKind") == "Quest" then
							return Root.Position, Prompt
						end
						local Distance = typeof(Known) == "Vector3" and (Root.Position - Known).Magnitude
						if Distance and Distance < 8 and Prompt.ActionText == "Talk" and (not NearbyDistance or Distance < NearbyDistance) then
							NearbyPosition = Root.Position
							NearbyPrompt = Prompt
							NearbyDistance = Distance
						end
					end
				end
			end
		end
	end
	if NearbyPrompt then
		return NearbyPosition, NearbyPrompt
	end
	if typeof(Known) == "Vector3" then
		return Known, nil
	end
end

function Suite.GetZone(Self, Quest)
	local Best, Distance
	for Index, Zone in Self.Native.Enemies.zones do
		if Zone.enemy == Quest.enemy then
			local Position = Zone.center
			local Region = Quest.city and Self.Native.Regions.get(Quest.city)
			if Region and Region.minY then
				local Island, Cost
				for Key, Candidate in Self.Native.Regions.islands or {} do
					local Center = Candidate.center
					local Length = Vector3.new(Center.X - Position.X, 0, Center.Z - Position.Z).Magnitude
					if not Cost or Length < Cost then
						Island = Candidate
						Cost = Length
					end
				end
				Position = Vector3.new(Position.X, Island and Island.center.Y or Region.center.Y, Position.Z)
			end
			local Cost = (Position - Self.Root.Position).Magnitude + math.max(0, (Self.ZoneVisits[Zone.id] or 0) - os.clock()) * 20
			if not Distance or Cost < Distance then
				Best = {Position = Position, Id = Zone.id}
				Distance = Cost
			end
		end
	end
	if not Best then
		local Position = Self.Native.Regions.timedSpot(Quest.enemy)
		if Position then
			Best = {Position = Position, Id = Quest.enemy}
		end
	end
	return Best
end

function Suite.QuestRequest(Self, Quest, Profile)
	local Now = os.clock()
	local Pending = Self.PendingQuest
	if Pending then
		if Pending.Authorized and not Pending.Sent then
			local Gui = Player:FindFirstChildOfClass("PlayerGui")
			local Shops = Gui and Gui:FindFirstChild("Shops")
			for Index, Dialog in CollectionService:GetTagged("NpcDialogue") do
				if Shops and Dialog:IsDescendantOf(Shops) and Dialog:IsA("GuiObject") and Dialog.Visible then
					Self.OwnedDialog = Dialog
					break
				end
			end
			Self.QuestRemote:FireServer("accept", Quest.id)
			Pending.Sent = true
			Pending.Started = Now
			Self:CloseDialog()
		end
		if Now - Pending.Started > 5 then
			Self.QuestBlocked[Quest.id] = Now + 15
			Self.PendingQuest = nil
			Self:CloseDialog()
			Self.Status = "Quest not confirmed; waiting before another request"
		else
			Self.Status = Pending.Sent and "Waiting for the server to accept the quest" or "Waiting for the quest-giver dialogue"
		end
		return
	end
	if Profile.lastQuest == Quest.id and Player:GetAttribute("Pass_QuestAnywhere") == true then
		Self.PendingQuest = {Quest = Quest, Kind = "Restart", Sent = true, Started = Now}
		Self.QuestRemote:FireServer("restart")
		return
	end
	local Position, Prompt = Self:Giver(Quest)
	if not Position then
		Self.QuestBlocked[Quest.id] = Now + 10
		Self.Status = "Waiting for the quest-giver location"
		return
	end
	local Range = Prompt and math.max(2, Prompt.MaxActivationDistance - 2) or 9
	if (Position - Self.Root.Position).Magnitude > Range then
		Self.Status = "Travelling to the " .. Quest.city .. " quest giver"
		if not Self:Travel(Position) then
			Self.QuestBlocked[Quest.id] = Now + 20
		end
		return
	end
	Self:StopFollowing()
	if not Prompt then
		Self:RequestStream(Position)
		Self.Status = "Loading the live quest-giver prompt"
		return
	end
	Self.PendingQuest = {Quest = Quest, Kind = "Accept", Started = Now}
	Prompt:InputHoldBegin()
	task.delay(math.max(0, Prompt.HoldDuration) + 0.05, function()
		if Prompt.Parent then
			pcall(Prompt.InputHoldEnd, Prompt)
		end
	end)
end

function Suite.FarmTick(Self, Profile, AttackProfile)
	local Active = Profile.quest
	local Quest = Active and Self.Native.Quests.get(Active.id)
	if Active and not Quest then
		Self:StopFollowing()
		Self.Status = "The active quest is not a supported city kill quest"
		return nil
	end
	if not Active then
		Quest = Self.PendingQuest and Self.PendingQuest.Quest or Self:ChooseQuest(Profile)
		if Quest then
			Self:QuestRequest(Quest, Profile)
		else
			Self.Status = "No eligible quest in this kingdom"
			Self:StopFollowing()
		end
		return nil
	end
	Self.PendingQuest = nil
	Self:CloseDialog()
	if (Active.progress or 0) >= Quest.count then
		Self:StopFollowing()
		Self.Status = "Waiting for confirmed quest completion"
		return nil
	end
	local Record = Self.Target
	local Valid = Self:ValidEnemy(Record, Quest.enemy)
	if not Valid or os.clock() >= (Self.NextTarget or 0) then
		local Candidate = Self:FindEnemy(Self.Root, AttackProfile, Quest.enemy)
		if not Valid or Candidate and (Candidate.Root.Position - Self.Root.Position).Magnitude + 8 < (Record.Root.Position - Self.Root.Position).Magnitude then
			Record = Candidate
		end
		Self.Target = Record
		Self.NextTarget = os.clock() + 0.4
	end
	if Record then
		Self:RequestStream(Record.Root.Position)
		if not Self:EnsureMotion() then
			Self.Status = "Waiting for character movement control"
			return nil
		end
		Self.Motion.Target = Record
		Self.Motion.Profile = AttackProfile
		Self:MotionStep()
		Self.Status = string.format("Farming %s / %.1f studs below", Record.Model.Name, Self.Depth)
		return Record
	end
	if os.clock() < (Self.NextScout or 0) then
		Self.Status = "Waiting for " .. Quest.enemy .. " to spawn"
		return nil
	end
	local Zone = Self:GetZone(Quest)
	if not Zone then
		Self:StopFollowing()
		Self.Status = "No spawn area available for " .. Quest.enemy
		return nil
	end
	Self.Status = "Loading " .. Quest.enemy .. " spawn area"
	if Self:Travel(Zone.Position) then
		Self.ZoneVisits[Zone.Id] = os.clock() + 8
		Self.NextScout = os.clock() + 1
		Self.Status = "Waiting for " .. Quest.enemy .. " to spawn"
	end
	return nil
end

-- World Boss mode: attacks the nearest loaded boss.
function Suite.FindBoss(Self)
	local Best, Cost
	for Model, Record in Self.Enemies do
		if Self:ValidEnemy(Record) then
			local Definition = Self.Native.Enemies.get(Record.Id)
			if Definition and Self:IsBoss(Definition, Model) then
				local Distance = (Record.Root.Position - Self.Root.Position).Magnitude
				if not Cost or Distance < Cost then
					Best = Record
					Cost = Distance
				end
			end
		end
	end
	return Best
end

function Suite.BossTick(Self, Profile, AttackProfile)
	Self.PendingQuest = nil
	Self:CloseDialog()
	local Record = Self:FindBoss()
	Self.Target = Record
	if not Record then
		Self:StopFollowing()
		Self.Status = "Waiting for a world boss to spawn"
		return nil
	end
	Self:RequestStream(Record.Root.Position)
	if not Self:EnsureMotion() then
		Self.Status = "Waiting for character movement control"
		return nil
	end
	Self.Motion.Target = Record
	Self.Motion.Profile = AttackProfile
	Self:MotionStep()
	Self.Status = string.format("Boss farm: %s / %.1f studs below", Record.Model.Name, Self.Depth)
	return Record
end

-- Selected mode: farms only the mobs/bosses ticked in the Targets tab.
function Suite.TargetPosition(Self, Id, Root)
	local Info = Self.EnemyInfo[Id]
	if not Info then
		return nil
	end
	local Record = Self:FindEnemy(Root, nil, Id)
	if Record then
		return Record.Root.Position, "live"
	end
	local Ok, Zone = pcall(Self.GetZone, Self, {enemy = Id, city = Info.City})
	if Ok and Zone then
		return Zone.Position, "spawn area"
	end
	return nil
end

function Suite.TeleportTarget(Self, Id)
	local Info = Id and Self.EnemyInfo[Id]
	if not Info then
		Self:Notify("Teleport", "Pick a target first.", 5, "warn")
		return false
	end
	local Character = Player.Character
	local Root = Character and Character:FindFirstChild("HumanoidRootPart")
	local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
	if not Root or not Humanoid or Humanoid.Health <= 0 or Root.Anchored or Player:GetAttribute("Warping") == true then
		Self:Notify("Teleport", "Character is not ready (dead, warping or anchored).", 5, "warn")
		return false
	end
	if not Self.NativeReady then
		Self:Notify("Teleport", "The game systems are still loading.", 5, "warn")
		return false
	end
	Self.Character = Character
	Self.Root = Root
	Self.Humanoid = Humanoid
	if Info.Realm ~= nil and Info.Realm ~= Self.Native.Realm.current() then
		Self:Notify("Teleport", tostring(Info.Name) .. " is in another kingdom (" .. tostring(Info.Realm) .. "). Travel there in-game first.", 6, "warn")
		return false
	end
	local Position, Source = Self:TargetPosition(Id, Root)
	if not Position then
		Self:Notify("Teleport", "No known location for " .. tostring(Info.Name) .. " (not spawned and no spawn area in the game data).", 6, "warn")
		return false
	end
	Self:RequestStream(Position)
	local Ground = Self:Ground(Position)
	local Destination = Ground or Position + Vector3.new(0, Humanoid.HipHeight + Root.Size.Y * 0.5 + 2, 0)
	if Self.Motion then
		Self.Motion.Position = Destination
	end
	Root.CFrame = CFrame.new(Destination)
	Root.AssemblyLinearVelocity = Vector3.zero
	Root.AssemblyAngularVelocity = Vector3.zero
	Self:Notify("Teleport", "Moved to " .. tostring(Info.Name) .. " (" .. Source .. ").", 4, "success")
	return true
end

function Suite.TeleportNearest(Self, Set, Label)
	local Character = Player.Character
	local Root = Character and Character:FindFirstChild("HumanoidRootPart")
	if not Root or not Self.NativeReady then
		Self:Notify("Teleport", "Character or game systems are not ready.", 5, "warn")
		return
	end
	if next(Set) == nil then
		Self:Notify("Teleport", "Select at least one of the " .. Label .. " first (Auto Farm tab).", 5, "warn")
		return
	end
	local CurrentRealm = Self.Native.Realm.current()
	local BestId, BestDistance
	for Id in Set do
		local Info = Self.EnemyInfo[Id]
		if Info and (Info.Realm == nil or Info.Realm == CurrentRealm) then
			local Position = Self:TargetPosition(Id, Root)
			if Position then
				local Distance = (Position - Root.Position).Magnitude
				if not BestDistance or Distance < BestDistance then
					BestId = Id
					BestDistance = Distance
				end
			end
		end
	end
	if not BestId then
		Self:Notify("Teleport", "None of the selected " .. Label .. " has a known location in this kingdom.", 6, "warn")
		return
	end
	Self:TeleportTarget(BestId)
end

function Suite.IsBoss(Self, Definition, Model)
	if Definition.boss == true or Definition.worldBoss == true or Definition.isBoss == true then
		return true
	end
	if Model and (Model:GetAttribute("Boss") == true or Model:GetAttribute("WorldBoss") == true or Model:GetAttribute("IsBoss") == true) then
		return true
	end
	return false
end

function Suite.RefreshNow(Self)
	if not Self.NativeReady then
		Self:Notify("Refresh", "Game systems are not ready yet: " .. tostring(Self.NativeStatus), 7, "warn")
		return
	end
	local Ok, Result = pcall(Self.RefreshTargets, Self)
	if not Ok then
		Self:Notify("Refresh", "Error: " .. string.sub(tostring(Result), 1, 120), 8, "error")
		return
	end
	local Mobs, Bosses, Loaded = 0, 0, 0
	local CurrentRealm = Self.Native.Realm.current()
	for Id, Info in Self.EnemyInfo do
		if Info.Realm == CurrentRealm then
			if Info.Boss then
				Bosses += 1
			else
				Mobs += 1
			end
		end
	end
	for Model in Self.Enemies do
		Loaded += 1
	end
	Self:Notify("Refresh", string.format("This kingdom: %d mobs | %d bosses | enemies loaded around you: %d%s", Mobs, Bosses, Loaded, Self.TargetsStatus and ("\n" .. Self.TargetsStatus) or ""), 7, Loaded > 0 and "success" or "warn")
end

function Suite.ListLoaded(Self)
	if not Self.NativeReady then
		Self:Notify("Enemies", "Game systems are not ready yet: " .. tostring(Self.NativeStatus), 7, "warn")
		return
	end
	Self.NextRushScan = 0
	pcall(Self.ScanOutsideEnemies, Self)
	local Lines, Count = {}, 0
	for Model, Record in Self.Enemies do
		Count += 1
		local Definition = type(Record.Id) == "string" and Self.Native.Enemies.get(Record.Id) or nil
		local Names = {}
		for Key in Model:GetAttributes() do
			table.insert(Names, Key)
		end
		table.sort(Names)
		local Line = string.format("%s [%s] boss=%s map=%s dungeon=%s path=%s attrs: %s", Model.Name, tostring(Record.Id), tostring(Definition and Self:IsBoss(Definition, Model)), tostring(type(Record.Id) == "string" and Self:WorldBossSignal(Record.Id)), tostring(Self:DungeonSignal(Record)), tostring(select(2, pcall(Model.GetFullName, Model))), table.concat(Names, ","))
		print("[Clover] " .. Line)
		if Count <= 6 then
			table.insert(Lines, Line)
		end
	end
	if Count == 0 then
		Self:Notify("Enemies", "No enemies are loaded around you. Walk closer to some, then try again.", 7, "warn")
		return
	end
	Self:Notify("Enemies", Count .. " loaded (full list printed to the console):\n" .. table.concat(Lines, "\n"), 12, "success")
end

function Suite.AddInfo(Self, Id, Info)
	if not Self.EnemyInfo[Id] then
		Self.EnemyInfo[Id] = Info
		Self.TargetsDirty = true
	end
end

function Suite.CollectTargets(Self)
	local Native = Self.Native
	local CurrentRealm = Native.Realm.current()
	local Errors = {}
	local Ok, Failure = pcall(function()
		for Index, Quest in Native.Quests.all do
			local Definition = Native.Enemies.get(Quest.enemy)
			if Definition and not Self.EnemyInfo[Quest.enemy] then
				local Region = Native.Regions.get(Quest.city)
				local Realm = Region and Region.realm or Native.World.getCity(Quest.city) and CurrentRealm
				Self:AddInfo(Quest.enemy, {
					Id = Quest.enemy,
					City = Quest.city,
					Realm = Realm,
					Boss = Self:IsBoss(Definition),
					Level = Quest.minLevel,
					Name = Definition.name or Quest.enemy
				})
			end
		end
	end)
	if not Ok then
		table.insert(Errors, "quests: " .. string.sub(tostring(Failure), 1, 60))
	end
	Ok, Failure = pcall(function()
		for Index, Zone in Native.Enemies.zones do
			if not Self.EnemyInfo[Zone.enemy] then
				local Definition = Native.Enemies.get(Zone.enemy)
				if Definition then
					Self:AddInfo(Zone.enemy, {
						Id = Zone.enemy,
						Boss = Self:IsBoss(Definition),
						Level = 0,
						Name = Definition.name or Zone.enemy
					})
				end
			end
		end
	end)
	if not Ok then
		table.insert(Errors, "zones: " .. string.sub(tostring(Failure), 1, 60))
	end
	Ok, Failure = pcall(function()
		for Model, Record in Self.Enemies do
			if type(Record.Id) == "string" then
				if Record.Root then
					local Old = Self.LastSeen[Record.Id]
					local Now = Record.Root.Position
					local Known = Self.EnemyInfo[Record.Id]
					if (not Known or Known.Boss) and (not Old or (Old - Now).Magnitude > 15) then
						Self.TargetsSaveDirty = true
					end
					Self.LastSeen[Record.Id] = Now
				end
				local Info = Self.EnemyInfo[Record.Id]
				local Definition = Native.Enemies.get(Record.Id)
				if Info then
					if Info.Realm == nil then
						Info.Realm = CurrentRealm
						Self.TargetsDirty = true
					end
					if not Info.Boss and Definition and Self:IsBoss(Definition, Model) then
						Info.Boss = true
						Self.TargetsDirty = true
					end
				elseif Definition then
					Self:AddInfo(Record.Id, {
						Id = Record.Id,
						Realm = CurrentRealm,
						Boss = Self:IsBoss(Definition, Model),
						Level = 0,
						Name = Definition.name or Model.Name
					})
				end
			end
		end
	end)
	if not Ok then
		table.insert(Errors, "map: " .. string.sub(tostring(Failure), 1, 60))
	end
	local Status = #Errors > 0 and ("Could not read " .. table.concat(Errors, "; ")) or nil
	if Status ~= Self.TargetsStatus then
		Self.TargetsStatus = Status
		Self.TargetsDirty = true
	end
end

function Suite.PublishTargets(Self)
	local Controls = Self.Controls
	if not Controls.MobList then
		return
	end
	local CurrentRealm = Self.Native.Realm.current()
	local List = {}
	for Id, Info in Self.EnemyInfo do
		if Info.Realm == CurrentRealm then
			table.insert(List, Info)
		end
	end
	table.sort(List, function(A, B)
		local CityA, CityB = tostring(A.City or "~"), tostring(B.City or "~")
		if CityA ~= CityB then
			return CityA < CityB
		end
		if A.Level ~= B.Level then
			return A.Level < B.Level
		end
		return A.Id < B.Id
	end)
	local Mobs, Bosses, All = {}, {}, {}
	for Index, Info in List do
		local Label = tostring(Info.Name)
		local Group = Info.City and tostring(Info.City) or tostring(Info.Realm)
		table.insert(Info.Boss and Bosses or Mobs, {Id = Info.Id, Label = Label, Group = Group})
		table.insert(All, {Id = Info.Id, Label = (Info.Boss and "[Boss] " or "") .. Label, Group = Group})
	end
	Controls.MobList:SetItems(Mobs)
	Controls.BossList:SetItems(Bosses)
	if Controls.RushList then
		local Rush = {}
		for Index, Item in Bosses do
			table.insert(Rush, {Id = Item.Id, Label = Item.Label .. (Self:WorldBossSignal(Item.Id) and " (map)" or ""), Group = Item.Group})
		end
		Controls.RushList:SetItems(Rush)
	end
	Controls.TeleportList:SetItems(All)
	if #All > 0 then
		local Found = false
		for Index, Item in All do
			if Item.Id == Self.TeleportChoice then
				Found = true
			end
		end
		if not Found then
			Self.TeleportChoice = All[1].Id
			Controls.TeleportList:SetCurrent(All[1].Id)
		end
	end
	Self.PublishedRealm = CurrentRealm
	Self.TargetsDirty = false
	Self.TargetsPublished = true
end

local TargetsFile = "CloverAdventure/targets.json"

function Suite.SaveKnownTargets(Self)
	Self.TargetsSaveDirty = false
	Self.NextTargetSave = os.clock() + 60
	local Enemies, Positions = {}, {}
	for Id, Info in Self.EnemyInfo do
		local Realm = Info.Realm
		if type(Realm) ~= "string" and type(Realm) ~= "number" then
			Realm = nil
		end
		local City = Info.City
		if type(City) ~= "string" and type(City) ~= "number" then
			City = nil
		end
		Enemies[Id] = {
			Name = tostring(Info.Name),
			City = City,
			Realm = Realm,
			Boss = Info.Boss == true,
			Level = type(Info.Level) == "number" and Info.Level or 0
		}
		local Position = Self.LastSeen[Id]
		if Info.Boss and typeof(Position) == "Vector3" then
			Positions[Id] = {Position.X, Position.Y, Position.Z}
		end
	end
	local Data = {Version = 1, Enemies = Enemies, Positions = Positions}
	if Self:ConfigPrepare() then
		local Ok, Text = pcall(HttpService.JSONEncode, HttpService, Data)
		if Ok then
			pcall(writefile, TargetsFile, Text)
		end
	else
		Environment.CloverTargets = Data
	end
end

function Suite.LoadKnownTargets(Self)
	local Data
	if Self:ConfigPrepare() then
		local Ok, Exists = pcall(function()
			return isfile(TargetsFile)
		end)
		if Ok and Exists then
			local Read, Text = pcall(readfile, TargetsFile)
			if Read then
				local Done, Decoded = pcall(HttpService.JSONDecode, HttpService, Text)
				if Done then
					Data = Decoded
				end
			end
		end
	else
		Data = Environment.CloverTargets
	end
	if type(Data) ~= "table" then
		return
	end
	if type(Data.Enemies) == "table" then
		for Id, Saved in Data.Enemies do
			if type(Id) == "string" and type(Saved) == "table" and not Self.EnemyInfo[Id] then
				Self.EnemyInfo[Id] = {
					Id = Id,
					Name = type(Saved.Name) == "string" and Saved.Name or Id,
					City = Saved.City,
					Realm = Saved.Realm,
					Boss = Saved.Boss == true,
					Level = type(Saved.Level) == "number" and Saved.Level or 0
				}
			end
		end
	end
	if type(Data.Positions) == "table" then
		for Id, Position in Data.Positions do
			if type(Id) == "string" and type(Position) == "table" and type(Position[1]) == "number" and type(Position[2]) == "number" and type(Position[3]) == "number" and not Self.LastSeen[Id] then
				Self.LastSeen[Id] = Vector3.new(Position[1], Position[2], Position[3])
			end
		end
	end
	Self.TargetsDirty = true
end

function Suite.ForgetKnownTargets(Self)
	table.clear(Self.EnemyInfo)
	table.clear(Self.LastSeen)
	table.clear(Self.LastVisit)
	if Self:ConfigPrepare() then
		pcall(function()
			if isfile(TargetsFile) then
				delfile(TargetsFile)
			end
		end)
	else
		Environment.CloverTargets = nil
	end
	Self.TargetsSaveDirty = false
	Self.TargetsDirty = true
	Self.ForceScan = true
end

function Suite.RefreshTargets(Self)
	Self:CollectTargets()
	if Self.Native.Realm.current() ~= Self.PublishedRealm then
		Self.TargetsDirty = true
	end
	if Self.TargetsDirty or not Self.TargetsPublished then
		Self.TargetsSaveDirty = true
		Self:PublishTargets()
	end
	if Self.TargetsSaveDirty and os.clock() >= (Self.NextTargetSave or 0) then
		pcall(Self.SaveKnownTargets, Self)
	end
end

function Suite.SelectedTick(Self, Profile, AttackProfile, Set, Label)
	Self.PendingQuest = nil
	Self:CloseDialog()
	local CurrentRealm = Self.Native.Realm.current()
	local Delay = Self.SwitchDelay
	local Record = Self.Target
	local Valid = Record and Set[Record.Id] and Self:ValidEnemy(Record)
	if not Valid or os.clock() >= (Self.NextTarget or 0) then
		local Best, Cost
		local Total, Loaded, OtherKingdom = 0, 0, 0
		for Id in Set do
			Total += 1
			local Info = Self.EnemyInfo[Id]
			if Info and (Info.Realm == nil or Info.Realm == CurrentRealm) then
				local Candidate = Self:FindEnemy(Self.Root, AttackProfile, Id)
				if Candidate then
					Loaded += 1
					Self.LastSeen[Id] = Candidate.Root.Position
					local Distance = (Candidate.Root.Position - Self.Root.Position).Magnitude
					if not Cost or Distance < Cost then
						Best = Candidate
						Cost = Distance
					end
				end
			else
				OtherKingdom += 1
			end
		end
		Self.Debug = string.format("Selected %d | loaded now %d | other kingdom %d | realm %s", Total, Loaded, OtherKingdom, tostring(CurrentRealm))
		if not Valid or Best and (Best.Root.Position - Self.Root.Position).Magnitude + 8 < (Record.Root.Position - Self.Root.Position).Magnitude then
			Record = Best
		end
		Self.Target = Record
		Self.NextTarget = os.clock() + 0.4
	end
	if Record then
		Self.WasFarming = true
		Self.LastFarmedId = Record.Id
		Self:RequestStream(Record.Root.Position)
		if not Self:EnsureMotion() then
			Self.Status = "Waiting for character movement control"
			return nil
		end
		Self.Motion.Target = Record
		Self.Motion.Profile = AttackProfile
		Self:MotionStep()
		Self.Status = string.format("Farming %s / %.1f studs below", Record.Model.Name, Self.Depth)
		return Record
	end
	if Self.WasFarming then
		Self.WasFarming = false
		Self.NextScout = os.clock() + Delay
		if Self.LastFarmedId then
			Self.LastVisit[Self.LastFarmedId] = os.clock()
		end
	end
	Self:StopFollowing()
	if next(Set) == nil then
		Self.Status = "No " .. Label .. " selected. Pick some in the Auto Farm tab."
		return nil
	end
	local Remaining = (Self.NextScout or 0) - os.clock()
	if Remaining > 0 then
		Self.Status = string.format("Waiting %ds, then moving to the next selected %s", math.ceil(Remaining), Label)
		return nil
	end
	if Self.Motion and Self.Motion.Gliding then
		Self.Status = "Travelling to the next selected " .. Label
		return nil
	end
	-- Round robin: go to the selected target that was visited the longest ago.
	local BestId, BestPosition, BestVisit, BestDistance
	local Missing = {}
	for Id in Set do
		local Info = Self.EnemyInfo[Id]
		if Info and (Info.Realm == nil or Info.Realm == CurrentRealm) then
			local Position
			if Info.Boss then
				Position = Self.LastSeen[Id]
			end
			if not Position then
				local Ok, Zone = pcall(Self.GetZone, Self, {enemy = Id, city = Info.City})
				if Ok and Zone then
					Position = Zone.Position
				end
			end
			if not Position then
				Position = Self.LastSeen[Id]
			end
			if Position then
				local Visit = Self.LastVisit[Id] or 0
				local Distance = (Position - Self.Root.Position).Magnitude
				if not BestId or Visit < BestVisit or Visit == BestVisit and Distance < BestDistance then
					BestId = Id
					BestPosition = Position
					BestVisit = Visit
					BestDistance = Distance
				end
			else
				table.insert(Missing, tostring(Info.Name))
			end
		end
	end
	if not BestId then
		Self.Status = #Missing > 0 and ("No known location for: " .. table.concat(Missing, ", ") .. ". Walk near them once, then press Refresh mob list.") or ("None of the selected " .. Label .. " are in this kingdom")
		return nil
	end
	local Name = Self.EnemyInfo[BestId] and Self.EnemyInfo[BestId].Name or BestId
	Self.Status = "Checking " .. tostring(Name)
	if Self:Travel(BestPosition, true) then
		Self.LastVisit[BestId] = os.clock()
		Self.NextScout = os.clock() + math.max(Delay, 1)
	end
	return nil
end

local ConfigFolder = "CloverAdventure"
local ConfigDirectory = "CloverAdventure/configs"

function Suite.ConfigFiles(Self)
	return type(writefile) == "function" and type(readfile) == "function" and type(isfolder) == "function" and type(makefolder) == "function" and type(listfiles) == "function" and type(delfile) == "function"
end

function Suite.ConfigName(Self, Text)
	local Name = string.gsub(tostring(Text or ""), "[^%w%s%-_]", "")
	Name = string.match(Name, "^%s*(.-)%s*$")
	if not Name or Name == "" then
		return nil
	end
	return string.sub(Name, 1, 30)
end

function Suite.ConfigStore(Self)
	Environment.CloverConfigs = Environment.CloverConfigs or {}
	return Environment.CloverConfigs
end

function Suite.ConfigPrepare(Self)
	if not Self:ConfigFiles() then
		return false
	end
	return (pcall(function()
		if not isfolder(ConfigFolder) then
			makefolder(ConfigFolder)
		end
		if not isfolder(ConfigDirectory) then
			makefolder(ConfigDirectory)
		end
	end))
end

function Suite.ConfigNames(Self)
	local Names = {}
	if Self:ConfigPrepare() then
		local Ok, Files = pcall(listfiles, ConfigDirectory)
		if Ok and type(Files) == "table" then
			for Index, Path in Files do
				local Name = string.match(tostring(Path), "([^/\\]+)%.json$")
				if Name then
					table.insert(Names, Name)
				end
			end
		end
	else
		for Name in Self:ConfigStore() do
			table.insert(Names, Name)
		end
	end
	table.sort(Names)
	return Names
end

function Suite.ConfigRead(Self, Name)
	if Self:ConfigPrepare() then
		local Ok, Text = pcall(readfile, ConfigDirectory .. "/" .. Name .. ".json")
		if not Ok then
			return nil
		end
		local Done, Data = pcall(HttpService.JSONDecode, HttpService, Text)
		if Done and type(Data) == "table" then
			return Data
		end
		return nil
	end
	return Self:ConfigStore()[Name]
end

function Suite.ConfigWrite(Self, Name, Data)
	if Self:ConfigPrepare() then
		local Ok, Text = pcall(HttpService.JSONEncode, HttpService, Data)
		if not Ok then
			return false
		end
		return (pcall(writefile, ConfigDirectory .. "/" .. Name .. ".json", Text))
	end
	Self:ConfigStore()[Name] = Data
	return true
end

function Suite.ConfigDelete(Self, Name)
	if Self:ConfigPrepare() then
		return (pcall(delfile, ConfigDirectory .. "/" .. Name .. ".json"))
	end
	Self:ConfigStore()[Name] = nil
	return true
end

-- Controls that are not saved in a config (debug tools and the position of the floating button).
Suite.ConfigSkip = {BossDebug = true, WatchButtons = true, LauncherX = true, LauncherY = true}
Suite.ConfigFlagKeys = {"Broom", "GroundFight", "RushSpend", "Potion", "Shop", "Union", "AutoAim", "RushEnter"}
Suite.ConfigNumberKeys = {"FlyHeight", "SpamTime", "CrestCap", "PotionLow", "PotionStop", "AutoAimRange", "RaidDepth"}

-- The config that is loaded by itself every time the script is executed.
local DefaultConfigFile = "CloverAdventure/default_config.txt"

function Suite.DefaultRead(Self)
	if Self:ConfigPrepare() and type(isfile) == "function" then
		local Has = pcall(isfile, DefaultConfigFile) and isfile(DefaultConfigFile)
		if Has then
			local Ok, Text = pcall(readfile, DefaultConfigFile)
			if Ok then
				return Self:ConfigName(Text)
			end
		end
		return nil
	end
	return Environment.CloverDefaultConfig
end

function Suite.DefaultWrite(Self, Name)
	Environment.CloverDefaultConfig = Name
	if Self:ConfigPrepare() then
		if Name then
			pcall(writefile, DefaultConfigFile, Name)
		elseif type(delfile) == "function" then
			pcall(delfile, DefaultConfigFile)
		end
	end
end

function Suite.LoadDefaultConfig(Self)
	local Name = Self:DefaultRead()
	if not Name then
		return
	end
	local Data = Self:ConfigRead(Name)
	if not Data then
		Self:Notify("Config", "The default config \"" .. Name .. "\" was not found.", 6, "warn")
		return
	end
	Self:DebugLog("config: loading the default config " .. Name)
	local Ok, Failure = pcall(Self.ConfigApply, Self, Data)
	Self.ConfigChoice = Name
	if Self.Controls.ConfigList then
		Self.Controls.ConfigList:SetCurrent(Name)
	end
	if Ok then
		Self:Notify("Config", "Loaded your default config \"" .. Name .. "\".", 5, "success")
	else
		Self:Notify("Config", "Default config loaded with an error: " .. string.sub(tostring(Failure), 1, 100), 7, "warn")
	end
end

function Suite.ConfigSnapshot(Self)
	local Mobs, Bosses, RushIds = {}, {}, {}
	for Id in Self.SelectedMobs do
		table.insert(Mobs, Id)
	end
	for Id in Self.SelectedBosses do
		table.insert(Bosses, Id)
	end
	for Id in Self.SelectedRush do
		table.insert(RushIds, Id)
	end
	table.sort(Mobs)
	table.sort(Bosses)
	table.sort(RushIds)
	local ShopIds = {}
	for Id in Self.SelectedShop do
		table.insert(ShopIds, Id)
	end
	table.sort(ShopIds)
	local Extra = {}
	for Index, Key in Self.ConfigFlagKeys do
		Extra[Key] = Self.Flags[Key] == true
	end
	local Numbers = {}
	for Index, Key in Self.ConfigNumberKeys do
		Numbers[Key] = Self[Key]
	end
	-- Every on/off switch and slider in the menu, by its control name (Chests, AutoAim, AutoAimRange ...).
	local Auto = {}
	for Key, Control in Self.Controls do
		if type(Control) == "table" and not Self.ConfigSkip[Key] then
			local Value = rawget(Control, "Value")
			if type(Value) == "boolean" or type(Value) == "number" then
				Auto[Key] = Value
			end
		end
	end
	return {
		Version = 3,
		Auto = Auto,
		AfkMethod = Self.AfkMethod,
		ExtraFlags = Extra,
		ExtraNumbers = Numbers,
		SmartWeapons = Self.SmartWeapons,
		ShopItems = ShopIds,
		Aura = Self.Flags.Aura,
		IncludeBossQuests = Self.Flags.Bosses,
		Slot = Self.Slot,
		Depth = Self.Depth,
		SwitchDelay = Self.SwitchDelay,
		AttackDelay = Self.AttackDelay,
		AutoSkills = Self.Flags.Skills,
		SmartSwitch = Self.Flags.SmartSwitch,
		SkillCooldown = Self.SkillCooldown,
		SkillInterval = Self.SkillInterval,
		WatchTimeout = Self.WatchTimeout,
		TravelSpeed = Self.TravelSpeed,
		SkillInput = Self.SkillInput,
		ShowStatus = Self.OverlayEnabled,
		Mobs = Mobs,
		Bosses = Bosses,
		Rush = RushIds
	}
end

function Suite.ConfigApply(Self, Data)
	local Controls = Self.Controls
	-- Every saved switch and slider first, each one on its own so one problem never stops the rest.
	if type(Data.Auto) == "table" then
		for Key, Value in Data.Auto do
			local Control = Controls[Key]
			if Control and not Self.ConfigSkip[Key] and (type(Value) == "boolean" or type(Value) == "number") then
				local Ok, Why = pcall(function()
					Control:Set(Value)
					if type(Value) == "number" and type(Self[Key]) == "number" then
						Self[Key] = Control:Get()
					elseif type(Value) == "boolean" and type(Self.Flags[Key]) == "boolean" then
						Self.Flags[Key] = Value
					end
				end)
				if not Ok then
					Self:DebugLog("config: could not set " .. tostring(Key) .. ": " .. tostring(Why))
				end
			end
		end
	end
	if type(Data.AfkMethod) == "string" then
		Self.AfkMethod = Data.AfkMethod
		pcall(function()
			Controls.AfkMethod:SetCurrent(Data.AfkMethod)
		end)
	end
	if Data.Aura ~= nil then
		Controls.Aura:Set(Data.Aura == true)
	end
	if Data.IncludeBossQuests ~= nil then
		Controls.Bosses:Set(Data.IncludeBossQuests == true)
	end
	if type(Data.Slot) == "string" then
		Self.Slot = Data.Slot
		Self.NextEquip = 0
		Controls.Slot:SetCurrent(Data.Slot)
	end
	if type(Data.Depth) == "number" then
		Controls.Depth:Set(Data.Depth)
	end
	if type(Data.SwitchDelay) == "number" then
		Controls.SwitchDelay:Set(Data.SwitchDelay)
	end
	if type(Data.AttackDelay) == "number" then
		Controls.AttackDelay:Set(Data.AttackDelay)
	end
	if Data.AutoSkills ~= nil then
		Controls.Skills:Set(Data.AutoSkills == true)
	end
	if Data.SmartSwitch ~= nil then
		Controls.SmartSwitch:Set(Data.SmartSwitch == true)
	end
	if type(Data.SkillCooldown) == "number" then
		Controls.SkillCooldown:Set(Data.SkillCooldown)
	end
	if type(Data.SkillInterval) == "number" then
		Controls.SkillInterval:Set(Data.SkillInterval)
	end
	if type(Data.WatchTimeout) == "number" then
		Controls.WatchTimeout:Set(Data.WatchTimeout)
	end
	if type(Data.TravelSpeed) == "number" then
		Controls.TravelSpeed:Set(Data.TravelSpeed)
	end
	if type(Data.SkillInput) == "string" then
		Self.SkillInput = Data.SkillInput
		Controls.SkillInput:SetCurrent(Data.SkillInput)
	end
	if Data.ShowStatus ~= nil then
		Controls.Overlay:Set(Data.ShowStatus == true)
	end
	-- The newer settings: each one on its own, so a problem with one never stops the rest.
	if type(Data.ExtraFlags) == "table" then
		for Index, Key in Self.ConfigFlagKeys do
			local Value = Data.ExtraFlags[Key]
			if Value ~= nil then
				local Ok, Why = pcall(function()
					if Controls[Key] then
						Controls[Key]:Set(Value == true)
					end
					if Self.Flags[Key] ~= (Value == true) then
						Self:Set(Key, Value == true)
					end
				end)
				if not Ok then
					Self:DebugLog("config: could not set " .. Key .. ": " .. tostring(Why))
				end
			end
		end
	end
	if type(Data.ExtraNumbers) == "table" then
		for Index, Key in Self.ConfigNumberKeys do
			local Value = Data.ExtraNumbers[Key]
			if type(Value) == "number" then
				local Ok, Why = pcall(function()
					if Controls[Key] then
						Controls[Key]:Set(Value)
					end
					Self[Key] = Value
				end)
				if not Ok then
					Self:DebugLog("config: could not set " .. Key .. ": " .. tostring(Why))
				end
			end
		end
	end
	if type(Data.SmartWeapons) == "string" then
		Self.SmartWeapons = Data.SmartWeapons
		Self.SmartChoice = nil
		pcall(function()
			Controls.SmartWeapons:SetCurrent(Data.SmartWeapons)
		end)
	end
	table.clear(Self.SelectedShop)
	if type(Data.ShopItems) == "table" then
		for Position, Id in Data.ShopItems do
			if type(Id) == "string" then
				Self.SelectedShop[Id] = true
			end
		end
	end
	if Controls.ShopList then
		Controls.ShopList:Refresh()
	end
	for Index, Pair in {{Self.SelectedMobs, Data.Mobs}, {Self.SelectedBosses, Data.Bosses}, {Self.SelectedRush, Data.Rush}} do
		table.clear(Pair[1])
		if type(Pair[2]) == "table" then
			for Position, Id in Pair[2] do
				if type(Id) == "string" then
					Pair[1][Id] = true
				end
			end
		end
	end
	Controls.MobList:Refresh()
	Controls.BossList:Refresh()
	Controls.RushList:Refresh()
	Self.Target = nil
end

-- Anti AFK: Roblox kicks you after 20 minutes without input, so we send a tiny input before that.
-- Which fake input the anti-AFK uses. A phone must get touch input: a mouse click or key press makes
-- the game think you switched to a PC and flip the interface.
function Suite.AntiAfkMethod(Self)
	local Choice = Self.AfkMethod
	if Choice == "Touch" or Choice == "Mouse" then
		return Choice
	end
	return (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled) and "Touch" or "Mouse"
end

function Suite.AntiAfkPing(Self)
	local Ok = false
	if Self:AntiAfkMethod() == "Touch" then
		-- A tiny tap in the bottom-left corner (the thumbstick area), sent as touch input.
		local Camera = workspace.CurrentCamera
		local View = Camera and Camera.ViewportSize or Vector2.new(800, 400)
		local X, Y = View.X * 0.06, View.Y * 0.88
		TouchCounter += 1
		local Id = TouchCounter
		Ok = WithIdentity(function()
			VirtualInputManager:SendTouchEvent(Id, 0, X, Y)
		end)
		if Ok then
			task.delay(0.08, WithIdentity, function()
				VirtualInputManager:SendTouchEvent(Id, 2, X, Y)
			end)
		end
	else
		Ok = pcall(function()
			local User = game:GetService("VirtualUser")
			User:CaptureController()
			User:ClickButton2(Vector2.new(0, 0))
		end)
		if not Ok then
			Ok = WithIdentity(function()
				VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
				task.delay(0.05, function()
					VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
				end)
			end)
		end
	end
	if Ok then
		Self.AfkPings = (Self.AfkPings or 0) + 1
		Self.LastAfkPing = os.clock()
	end
	return Ok
end

function Suite.AntiAfkStep(Self)
	if not Self.Flags.AntiAfk then
		return
	end
	local Now = os.clock()
	if Now >= (Self.NextAfkPing or 0) then
		Self.NextAfkPing = Now + 300
		Self:AntiAfkPing()
	end
end

-- The game reports you as idle: answer once, not on every report.
table.insert(Suite.Connections, Player.Idled:Connect(function()
	if not Suite.Dead and Suite.Flags.AntiAfk and os.clock() - (Suite.LastAfkPing or -1000) > 90 then
		Suite:AntiAfkPing()
	end
end))

function Suite.UpdateStatus(Self)
	local Clock = os.clock()
	if Clock < (Self.NextStatusUpdate or 0) then
		return
	end
	Self.NextStatusUpdate = Clock + 0.25
	if Self.Flags.Farm and Self.Mode == "Raid" and Self.Status ~= Self.LastLoggedStatus then
		Self.LastLoggedStatus = Self.Status
		if not string.find(tostring(Self.Status), "wave ", 1, true) then
			Self:DebugLog("status: " .. tostring(Self.Status))
		end
	end
	local Label = Self.StatusLabel
	if not Label or not Label.Parent then
		return
	end
	Label.Visible = Self.OverlayEnabled and (Self.Flags.Farm or Self.Flags.Aura or Self.Flags.Chests or not Self.NativeReady)
	if Label.Visible then
		local Names = {Mobs = "Auto Farm", Bosses = "Auto World Boss", BossRush = "Boss Rush", Raid = "Auto Raid", Dungeon = "Auto Dungeon", Quest = "Auto Quest"}
		local Text = (Self.Flags.Farm and (tostring(Names[Self.Mode]) .. "\n") or "") .. tostring(Self.Status) .. "\n" .. tostring(Self.CombatStatus) .. (Self.Debug and ("\n" .. Self.Debug) or "") .. ((Self.NativeReady and (Self.Flags.Skills or Self.Flags.SmartSwitch)) and string.format("\n%s | ready skills %d/%d", tostring(Self.Native.State.slot), Self:ReadySkills(Self.Native.State.slot), #SkillKeys) or "")
		if Label.Text ~= Text then
			Label.Text = Text
		end
	end
end

-- Auto Raid: talk to Warden Rhoswen Ashe, fight the waves, leave through the portal, repeat ----
Suite.RaidNpcWords = {"rhoswen", "warden"}
Suite.RaidLeaveWords = {"leave", "exit", "claim", "collect", "continue", "finish", "return", "ok"}
Suite.RaidExitWords = {"portal", "exit", "leave", "return", "depart"}
Suite.RaidGoWords = {"start", "enter", "begin", "confirm", "ready", "accept", "yes"}

-- The game tells the client about the raid through the "Raid" remote:
-- "state" {state = wave / break / boss / cleared, wave, waves, left, timeLeft, ...}, "wave" N, "result" {...}.
function Suite.HookRaid(Self)
	if Self.RaidHooked then
		return
	end
	local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local Remote = Remotes and Remotes:FindFirstChild("Raid", true)
	if not Remote or not Remote:IsA("RemoteEvent") then
		return
	end
	Self.RaidHooked = true
	Self.RaidRemote = Remote
	local Townsfolk = Remotes:FindFirstChild("Townsfolk")
	if Townsfolk and Townsfolk:IsA("RemoteEvent") then
		Self.TownsfolkRemote = Townsfolk
		table.insert(Self.Connections, Townsfolk.OnClientEvent:Connect(function(A)
			if type(A) == "table" and A.role == "raid" and type(A.id) == "string" then
				Self.RaidNpcId = A.id
			end
		end))
	end
	table.insert(Self.Connections, Remote.OnClientEvent:Connect(function(Kind, A)
		if Self.Dead then
			return
		end
		local Now = os.clock()
		if Kind ~= "state" and Kind ~= "lobby" then
			Self:DebugLog("raid msg: " .. tostring(Kind))
		end
		if Kind == "menu" then
			Self.RaidMenuAt = Now
		elseif Kind == "lobby" and type(A) == "table" then
			if not Self.RaidLobby then
				Self:DebugLog("raid lobby opened: " .. tostring(A.raid) .. ", starts in " .. tostring(A.endsIn))
			end
			Self.RaidLobby = A
			Self.RaidLobbySeen = Now
		elseif Kind == "state" and type(A) == "table" then
			if A.state == "cleared" and Now < (Self.IgnoreCleared or 0) then
				return
			end
			Self.RaidState = A
			Self.RaidSeen = Now
		elseif Kind == "wave" then
			Self.RaidSeen = Now
		elseif Kind == "result" and type(A) == "table" then
			Self.RaidSeen = Now
			if A.cleared == true and Now >= (Self.IgnoreCleared or 0) then
				Self.RaidRuns += 1
				Self:Notify("Raid cleared", string.format("Run %d: +%s gold, +%s xp, +%s fragments (%ss)", Self.RaidRuns, tostring(A.gold), tostring(A.xp), tostring(A.fragments), tostring(A.time)), 7, "success")
			end
		end
	end))
end

function Suite.SaveRaidSettings(Self)
	local Spot = Self.RaidNpcSpot
	local Circle = Self.RaidCircleSpot
	local Door = Self.RushDoorSpot
	if typeof(Spot) ~= "Vector3" and typeof(Circle) ~= "Vector3" and typeof(Door) ~= "Vector3" then
		return
	end
	local Data = {}
	if typeof(Door) == "Vector3" then
		Data.Door = {Door.X, Door.Y, Door.Z}
	end
	if typeof(Spot) == "Vector3" then
		Data.Spot = {Spot.X, Spot.Y, Spot.Z}
	end
	if typeof(Circle) == "Vector3" then
		Data.Circle = {Circle.X, Circle.Y, Circle.Z}
	end
	if Self:ConfigPrepare() then
		local Ok, Text = pcall(HttpService.JSONEncode, HttpService, Data)
		if Ok then
			pcall(writefile, "CloverAdventure/raid.json", Text)
		end
	else
		Environment.CloverRaid = Data
	end
end

function Suite.LoadRaidSettings(Self)
	if typeof(Self.RaidNpcSpot) == "Vector3" and typeof(Self.RaidCircleSpot) == "Vector3" and typeof(Self.RushDoorSpot) == "Vector3" then
		return
	end
	local Data
	if Self:ConfigPrepare() then
		local Ok, Exists = pcall(function()
			return isfile("CloverAdventure/raid.json")
		end)
		if Ok and Exists then
			local Read, Text = pcall(readfile, "CloverAdventure/raid.json")
			if Read then
				local Done, Decoded = pcall(HttpService.JSONDecode, HttpService, Text)
				if Done then
					Data = Decoded
				end
			end
		end
	else
		Data = Environment.CloverRaid
	end
	if type(Data) == "table" and type(Data.Spot) == "table" and type(Data.Spot[1]) == "number" and type(Data.Spot[2]) == "number" and type(Data.Spot[3]) == "number" and typeof(Self.RaidNpcSpot) ~= "Vector3" then
		Self.RaidNpcSpot = Vector3.new(Data.Spot[1], Data.Spot[2], Data.Spot[3])
	end
	if type(Data) == "table" and type(Data.Door) == "table" and type(Data.Door[1]) == "number" and type(Data.Door[2]) == "number" and type(Data.Door[3]) == "number" and typeof(Self.RushDoorSpot) ~= "Vector3" then
		Self.RushDoorSpot = Vector3.new(Data.Door[1], Data.Door[2], Data.Door[3])
	end
	if type(Data) == "table" and type(Data.Circle) == "table" and type(Data.Circle[1]) == "number" and type(Data.Circle[2]) == "number" and type(Data.Circle[3]) == "number" and typeof(Self.RaidCircleSpot) ~= "Vector3" then
		Self.RaidCircleSpot = Vector3.new(Data.Circle[1], Data.Circle[2], Data.Circle[3])
	end
end

function Suite.SaveCircleSpot(Self)
	local Character = Player.Character
	local Root = Character and Character:FindFirstChild("HumanoidRootPart")
	if not Root then
		Self:Notify("Auto Raid", "Character is not ready.", 5, "warn")
		return
	end
	Self.RaidCircleSpot = Root.Position
	Self:SaveRaidSettings()
	Self:Notify("Auto Raid", string.format("Saved the raid circle spot (%.0f, %.0f, %.0f).", Root.Position.X, Root.Position.Y, Root.Position.Z), 5, "success")
end

function Suite.SaveRaidSpot(Self, Announce)
	local Character = Player.Character
	local Root = Character and Character:FindFirstChild("HumanoidRootPart")
	if not Root then
		Self:Notify("Auto Raid", "Character is not ready.", 5, "warn")
		return
	end
	Self.RaidNpcSpot = Root.Position
	Self:SaveRaidSettings()
	if Announce then
		Self:Notify("Auto Raid", "Saved this spot as Warden Rhoswen Ashe's position.", 5, "success")
	end
end

-- Where Warden Rhoswen Ashe stands, and her talk prompt if she is loaded.
function Suite.RaidNpcInfo(Self, Root)
	local Prompt, At = Self:FindKeywordPrompt(Self.RaidNpcWords, Root.Position, 4)
	if Prompt and At then
		if not Self.RaidNpcSpot or (Self.RaidNpcSpot - At).Magnitude > 5 then
			Self.RaidNpcSpot = At
			Self:SaveRaidSettings()
		end
		return At, Prompt
	end
	if typeof(Self.RaidNpcSpot) == "Vector3" then
		return Self.RaidNpcSpot, nil
	end
	local Now = os.clock()
	if Now >= (Self.NextRaidScan or 0) then
		Self.NextRaidScan = Now + 4
		local Found = Self:FindNamedPosition("rhoswen")
		if Found then
			Self.RaidNpcSpot = Found
			Self:SaveRaidSettings()
			return Found, nil
		end
	end
	for Key, Value in ReplicatedStorage:GetAttributes() do
		local Lower = string.lower(Key)
		if typeof(Value) == "Vector3" and string.find(Lower, "npcspot", 1, true) and (string.find(Lower, "raid", 1, true) or string.find(Lower, "warden", 1, true) or string.find(Lower, "rhoswen", 1, true)) then
			return Value, nil
		end
	end
	return nil, nil
end

-- Clicks the first visible on-screen button whose text contains one of the words.
function Suite.ClickContains(Self, Words)
	local Gui = Player:FindFirstChildOfClass("PlayerGui")
	if not Gui then
		return false
	end
	for Index, Object in Gui:GetDescendants() do
		if Object:IsA("GuiButton") and not (Self.Gui and Object:IsDescendantOf(Self.Gui)) and EffectivelyVisible(Object) then
			local Text = ButtonLabel(Object)
			for Order, Word in Words do
				if Word ~= "" and string.find(Text, Word, 1, true) then
					if not FireButton(Object) then
						local X, Y = RawCenter(Object)
						TapRaw(X, Y)
					end
					return true
				end
			end
		end
	end
	return false
end

-- Button watcher: logs every button (and NPC dialogue text) the moment it becomes visible.
function Suite.ButtonWatchStep(Self)
	if not Self.WatchButtons then
		Self.ButtonSeen = nil
		return
	end
	local Now = os.clock()
	if Now < (Self.NextButtonWatch or 0) then
		return
	end
	Self.NextButtonWatch = Now + 0.7
	local Gui = Player:FindFirstChildOfClass("PlayerGui")
	if not Gui then
		return
	end
	Self.SpyBegan = Self.SpyBegan or Now
	local Current = {}
	local Previous = Self.ButtonSeen
	for Index, Object in Gui:GetDescendants() do
		if Object:IsA("GuiButton") and EffectivelyVisible(Object) and not (Self.Gui and Object:IsDescendantOf(Self.Gui)) then
			local Text = Object:IsA("TextButton") and Object.Text or ""
			if Text == "" then
				local Child = Object:FindFirstChildWhichIsA("TextLabel", true)
				Text = Child and Child.Text or ""
			end
			Current[Object] = true
			if Previous and not Previous[Object] then
				Self:SpyAdd(string.format("BUTTON text=%q name=%s path=%s", string.sub(Text, 1, 40), Object.Name, Object:GetFullName()))
			end
		elseif Object:IsA("TextLabel") and Object.Text ~= "" and #Object.Text <= 120 and EffectivelyVisible(Object) and not (Self.Gui and Object:IsDescendantOf(Self.Gui)) then
			local Dialogue = false
			for Order, Tagged in CollectionService:GetTagged("NpcDialogue") do
				if Object:IsDescendantOf(Tagged) then
					Dialogue = true
					break
				end
			end
			if Dialogue then
				Current[Object] = true
				if Previous and not Previous[Object] then
					Self:SpyAdd(string.format("DIALOGUE TEXT %q <%s>", string.sub(Object.Text, 1, 80), Object.Name))
				end
			end
		end
	end
	Self.ButtonSeen = Current
end

-- Dumps the game's travel/kingdom data so a kingdom teleport can be built from it.
-- Kingdom travel: the game sends Travel:FireServer("go", <Kingdom>, <envoy city>) and then teleports to another place,
-- which wipes this script. So we queue a reload for the next place first.
Suite.Kingdoms = {"Clover", "Diamond", "Spade", "Heart"}

function Suite.QueueReload(Self)
	if Self.ReloadOnTeleport == false then
		return false, "reload is turned off"
	end
	if type(queue_on_teleport) ~= "function" then
		return false, "your executor has no queue_on_teleport"
	end
	local Ok, Exists = pcall(function()
		return isfile("CloverSuite.lua")
	end)
	if not (Ok and Exists) then
		return false, "CloverSuite.lua was not found in your executor's workspace folder"
	end
	local Queued = pcall(queue_on_teleport, 'getgenv().CloverKeepSettings = true task.wait(6) loadstring(readfile("CloverSuite.lua"))()')
	return Queued, Queued and "queued" or "queue_on_teleport failed"
end

function Suite.GoKingdom(Self, Kingdom)
	if Self.KingdomBusy then
		Self:Notify("Kingdom", "Already working on a teleport.", 4, "warn")
		return
	end
	if not Self.NativeReady then
		Self:Notify("Kingdom", "The game systems are still loading.", 5, "warn")
		return
	end
	if Self.Flags.Farm then
		Self:Notify("Kingdom", "Turn the farm off first.", 5, "warn")
		return
	end
	local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local Remote = Remotes and Remotes:FindFirstChild("Travel", true)
	if not Remote or not Remote:IsA("RemoteEvent") then
		Self:Notify("Kingdom", "The game's Travel remote was not found.", 6, "error")
		return
	end
	if tostring(Self.Native.Realm.current()) == Kingdom then
		Self:Notify("Kingdom", "You are already in the " .. Kingdom .. " Kingdom.", 5, "warn")
		return
	end
	Self.KingdomBusy = true
	task.spawn(function()
		local function Travelling()
			local Value = Player:GetAttribute("Travelling")
			return Value ~= nil and Value ~= false and Value ~= ""
		end
		local Reloaded, Why = Self:QueueReload()
		local Cities = {}
		local function Add(Id)
			if type(Id) == "string" and Id ~= "" and not table.find(Cities, Id) then
				table.insert(Cities, Id)
			end
		end
		local function Attempt(City)
			Self:DebugLog("kingdom: go " .. Kingdom .. " via " .. City)
			pcall(function()
				Remote:FireServer("go", Kingdom, City)
			end)
			local Until = os.clock() + 2.5
			while os.clock() < Until and not Self.Dead do
				if Travelling() then
					return true
				end
				task.wait(0.2)
			end
			return false
		end
		local Done = false
		Add(Self.EnvoyCity)
		pcall(function()
			for Index, City in Self.Native.World.cities do
				Add(City.id)
				Add(City.name)
			end
		end)
		for Index, City in Cities do
			if Self.Dead then
				break
			end
			Done = Attempt(City)
			if Done then
				break
			end
		end
		-- Not accepted from here: go to a Border Envoy, talk to it, then send the travel request.
		if not Done and not Self.Dead then
			local Character = Player.Character
			local Root = Character and Character:FindFirstChild("HumanoidRootPart")
			if Root then
				local Prompt, At = Self:FindKeywordPrompt({"envoy"}, Root.Position, 4)
				if Prompt and At then
					Self:RequestStream(At)
					Root.CFrame = CFrame.new(At + Vector3.new(0, 3, 0))
					task.wait(0.8)
					FirePrompt(Prompt)
					task.wait(2)
					if Self.EnvoyCity then
						Done = Attempt(Self.EnvoyCity)
					end
				end
			end
		end
		Self.KingdomBusy = false
		if Self.Dead then
			return
		end
		if Done then
			Self:Notify("Kingdom", "Travelling to the " .. Kingdom .. " Kingdom." .. (Reloaded and " The script will start again by itself after you arrive." or ("\nNo auto re-run: " .. tostring(Why) .. ".")), 8, "success")
		else
			Self:Notify("Kingdom", "The game did not start the trip. Stand next to a Border Envoy and try again, or send me the debug log.", 8, "warn")
		end
	end)
end

function Suite.PrintTravelData(Self)
	local Lines, Size = {}, 0
	local function Add(Text)
		Text = string.sub(tostring(Text), 1, 170)
		if Size + #Text > 6000 then
			return
		end
		Size += #Text + 1
		table.insert(Lines, Text)
	end
	local function Brief(Value)
		if type(Value) == "table" then
			local Names, Count = {}, 0
			for Key in Value do
				Count += 1
				if Count <= 10 then
					table.insert(Names, tostring(Key))
				end
			end
			return "{" .. Count .. ": " .. table.concat(Names, ",") .. (Count > 10 and ",..." or "") .. "}"
		end
		return tostring(Value)
	end
	Add("=== Clover travel data v" .. tostring(Self.Version) .. " ===")
	if Self.NativeReady then
		Add("Realm.current = " .. tostring(Self.Native.Realm.current()))
		for Index, Name in {"Realm", "Regions", "World"} do
			local Keys = {}
			for Key, Value in Self.Native[Name] do
				table.insert(Keys, tostring(Key) .. ":" .. typeof(Value))
			end
			table.sort(Keys)
			Add("[" .. Name .. "] " .. table.concat(Keys, ", "))
		end
		for Index, Name in {"islands", "realms", "list", "all", "kingdoms", "cities"} do
			local Value = Self.Native.Regions[Name] or Self.Native.Realm[Name] or Self.Native.World[Name]
			if type(Value) == "table" then
				Add(Name .. " = " .. Brief(Value))
				local Shown = 0
				for Key, Item in Value do
					Shown += 1
					if Shown > 8 then
						break
					end
					Add("  " .. tostring(Key) .. " = " .. Brief(Item))
				end
			end
		end
	else
		Add("game systems not ready")
	end
	local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if Remotes then
		local Names = {}
		for Index, Object in Remotes:GetDescendants() do
			if Object:IsA("RemoteEvent") or Object:IsA("RemoteFunction") then
				table.insert(Names, Object.Name)
			end
		end
		table.sort(Names)
		Add("[Remotes] " .. table.concat(Names, ","))
	end
	for Key, Value in Player:GetAttributes() do
		local Lower = string.lower(Key)
		if string.find(Lower, "warp", 1, true) or string.find(Lower, "realm", 1, true) or string.find(Lower, "kingdom", 1, true) or string.find(Lower, "city", 1, true) or string.find(Lower, "region", 1, true) then
			Add("attr " .. Key .. " = " .. tostring(Value))
		end
	end
	for Key, Value in ReplicatedStorage:GetAttributes() do
		local Lower = string.lower(Key)
		if string.find(Lower, "realm", 1, true) or string.find(Lower, "portal", 1, true) or string.find(Lower, "travel", 1, true) or string.find(Lower, "dock", 1, true) or string.find(Lower, "boat", 1, true) then
			Add("rs attr " .. Key .. " = " .. tostring(Value))
		end
	end
	local Report = table.concat(Lines, "\n")
	print(Report)
	local Clip = setclipboard or toclipboard
	local Copied = false
	if type(Clip) == "function" then
		Copied = pcall(Clip, Report)
	end
	Self:Notify("Travel data", (Copied and "Report copied to your clipboard. Paste it into the chat." or "Report printed to the console (F9).") .. " " .. #Lines .. " lines.", 8, "success")
end

function Suite.PrintButtons(Self)
	local Gui = Player:FindFirstChildOfClass("PlayerGui")
	if not Gui then
		return
	end
	local Lines = {}
	for Index, Object in Gui:GetDescendants() do
		if Object:IsA("GuiButton") and not (Self.Gui and Object:IsDescendantOf(Self.Gui)) and EffectivelyVisible(Object) then
			local Text = Object:IsA("TextButton") and Object.Text or ""
			if Text == "" then
				local Child = Object:FindFirstChildWhichIsA("TextLabel", true)
				Text = Child and Child.Text or ""
			end
			table.insert(Lines, string.format("[button] text=\"%s\" name=%s path=%s", tostring(Text), Object.Name, Object:GetFullName()))
		end
	end
	for Index, Line in Lines do
		print("[Clover] " .. Line)
	end
	local Preview = {}
	for Index = 1, math.min(8, #Lines) do
		table.insert(Preview, string.sub(Lines[Index], 1, 100))
	end
	Self:Notify("Visible buttons", #Lines .. " buttons (full list printed to the console, F9):\n" .. table.concat(Preview, "\n"), 12, "success")
end

-- Fights every enemy that is loaded (minions first, the boss last).
function Suite.RaidFight(Self, AttackProfile)
	local Now = os.clock()
	local Record = Self:FindAnyEnemy(Self.Root.Position, 3000, true)
	if not Record then
		Self:ScanOutsideEnemies()
		Record = Self:FindAnyEnemy(Self.Root.Position, 3000, true)
	end
	if Record then
		if Self.FightRecord ~= Record then
			Self.FightRecord = Record
			Self.FightSince = Now
		elseif Now - Self.FightSince > 120 then
			Self.IgnoreEnemy[Record] = Now + 60
			Self.FightRecord = nil
			Record = nil
		end
	else
		Self.FightRecord = nil
	end
	Self.Target = Record
	if not Record then
		return nil
	end
	Self:RequestStream(Record.Root.Position)
	if not Self:EnsureMotion() then
		Self.Status = "Waiting for character movement control"
		return nil
	end
	Self.Motion.Target = Record
	Self.Motion.Profile = AttackProfile
	Self:MotionStep()
	return Record
end

-- The floor list (BossRushHud "...Window") stays open after you climb. Close it once you are inside.
function Suite.RushWindowStep(Self)
	local Now = os.clock()
	if Now < (Self.NextRushWindow or 0) then
		return
	end
	Self.NextRushWindow = Now + 1
	if Player:GetAttribute("Dungeon") ~= "BossRush" then
		Self.RushWindowTries = 0
		return
	end
	local Gui = Player:FindFirstChildOfClass("PlayerGui")
	local Hud = Gui and Gui:FindFirstChild("BossRushHud")
	if not Hud then
		return
	end
	for Index, Window in Hud:GetChildren() do
		if Window:IsA("GuiObject") and string.sub(Window.Name, -6) == "Window" and EffectivelyVisible(Window) then
			Self.RushWindowTries = (Self.RushWindowTries or 0) + 1
			local Close = Window:FindFirstChild("Close", true)
			if Self.RushWindowTries > 3 then
				Window.Visible = false
				Self:DebugLog("rush: hid the floor list directly")
			elseif Close and Close:IsA("GuiButton") then
				if not FireButton(Close) then
					local X, Y = RawCenter(Close)
					TapRaw(X, Y)
				end
				Self:DebugLog("rush: closed the floor list")
			else
				Window.Visible = false
			end
		end
	end
end

function Suite.HookRush(Self)
	if Self.RushHooked then
		return
	end
	local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local Remote = Remotes and Remotes:FindFirstChild("BossRush", true)
	if not Remote or not Remote:IsA("RemoteEvent") then
		return
	end
	Self.RushHooked = true
	Self.RushRemote = Remote
	table.insert(Self.Connections, Remote.OnClientEvent:Connect(function(Kind, A)
		if Self.Dead then
			return
		end
		if Kind == "menu" and type(A) == "table" then
			Self.RushMenu = A
			Self.RushMenuAt = os.clock()
			Self:DebugLog("rush msg: menu")
		elseif Kind == "shop" and type(A) == "table" and type(A.items) == "table" then
			Self.ShopData = A
			Self.ShopDataAt = os.clock()
			Self.ShopDirty = true
			Self.ShopFails = 0
			Self:DebugLog("shop msg: " .. #A.items .. " items")
		end
	end))
end

-- Brannoc's Trophy Hall shop (Townsfolk id SpireQuartermaster, paid with Gauntlet Crests).
-- The game answers Townsfolk "shop" with BossRush "shop" {items = {{id, name, cost, bought, locked, owned, shelf}}},
-- and a purchase is BossRush:FireServer("buy", id), answered by a fresh "shop" message.
function Suite.ShopRequest(Self)
	Self:HookRush()
	local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local Townsfolk = Self.TownsfolkRemote or (Remotes and Remotes:FindFirstChild("Townsfolk"))
	if not Townsfolk then
		return false
	end
	Self.ShopAskedAt = os.clock()
	pcall(Townsfolk.FireServer, Townsfolk, "shop", "SpireQuartermaster")
	return true
end

function Suite.ShopPublish(Self)
	Self.ShopDirty = false
	local List = {}
	local Data = Self.ShopData
	if Data and Self.Controls.ShopList then
		for Index, Item in Data.items do
			if type(Item) == "table" and type(Item.id) == "string" then
				table.insert(List, {Id = Item.id, Label = tostring(Item.name or Item.id) .. " - " .. tostring(Item.cost or "?") .. " crests", Group = tostring(Item.shelf or "Shop")})
			end
		end
		-- Only rebuild the dropdown when the item list really changed. Every purchase makes the game resend
		-- the shop, and rebuilding the list each time made it jump while you were ticking items.
		local Parts = {}
		for Index, Entry in List do
			Parts[Index] = Entry.Id .. "|" .. Entry.Label
		end
		local Signature = table.concat(Parts, ";")
		if Signature ~= Self.ShopSignature then
			Self.ShopSignature = Signature
			Self.Controls.ShopList:SetItems(List)
		end
	end
end

function Suite.ShopItem(Self, Id)
	local Data = Self.ShopData
	if Data then
		for Index, Item in Data.items do
			if type(Item) == "table" and Item.id == Id then
				return Item
			end
		end
	end
	return nil
end

function Suite.ShopStep(Self)
	if Self.ShopDirty then
		Self.ShopDirty = false
		-- Building the rows needs the higher thread identity (the plain loop is refused).
		local Ok, Why = true, nil
		WithIdentity(function()
			Ok, Why = pcall(Self.ShopPublish, Self)
		end)
		if not Ok then
			Self.ShopSignature = nil
			Self:DebugLog("shop list error: " .. tostring(Why))
		end
	end
	if Self.Dead or not (Self.Flags.Shop or Self.Spending) then
		return
	end
	local Now = os.clock()
	if Now < (Self.ShopNext or 0) then
		return
	end
	if Player:GetAttribute("Dungeon") ~= nil then
		Self.ShopNext = Now + 5
		return
	end
	if next(Self.SelectedShop) == nil then
		Self.ShopNext = Now + 5
		return
	end
	local Crests = tonumber(Player:GetAttribute("Crests")) or 0
	local Pending = Self.ShopPending
	if Pending then
		if (Self.ShopDataAt or 0) <= Pending.At and Now - Pending.At < 2.5 then
			return
		end
		Self.ShopPending = nil
		local Item = Self:ShopItem(Pending.Id)
		local Worked = Crests < Pending.Crests or (Item and (tonumber(Item.bought) or 0) > Pending.Bought)
		if Worked then
			Self:DebugLog("shop: bought " .. tostring(Pending.Name) .. ", crests " .. tostring(Crests))
			Self:Notify("Shop", "Bought " .. tostring(Pending.Name), 4, "success")
		else
			Self.ShopBlocked[Pending.Id] = Now + 600
			Self:DebugLog("shop: " .. tostring(Pending.Name) .. " did not go through (daily limit, or you are too far from Brannoc), pausing it for 10 min")
		end
	end
	if not Self.ShopData or Now - (Self.ShopDataAt or 0) > 90 then
		Self.ShopFails = (Self.ShopFails or 0) + 1
		if Self.ShopFails > 3 then
			Self.ShopFails = 0
			Self.ShopNext = Now + 60
			Self.ShopIdle = true
			Self:Notify("Shop", "Brannoc's shop did not answer. Stand near him and try again.", 6, "warn")
			return
		end
		Self:ShopRequest()
		Self.ShopNext = Now + 3
		return
	end
	for Index, Item in Self.ShopData.items do
		if type(Item) == "table" and Self.SelectedShop[Item.id] and Now >= (Self.ShopBlocked[Item.id] or 0) then
			local Cost = tonumber(Item.cost) or math.huge
			local Limit = tonumber(Item.limit or Item.max or Item.daily or Item.stock)
			local Bought = tonumber(Item.bought) or 0
			if Item.locked ~= true and Item.owned ~= true and Cost <= Crests and not (Limit and Bought >= Limit) then
				local Remote = Self.RushRemote
				if Remote then
					Self.ShopIdle = false
					Self.ShopPending = {Id = Item.id, Name = Item.name or Item.id, At = Now, Crests = Crests, Bought = Bought}
					pcall(Remote.FireServer, Remote, "buy", Item.id)
					Self.ShopNext = Now + 0.5
					return
				end
			end
		end
	end
	Self.ShopIdle = true
	-- Nothing was bought: say why for each ticked item, at most once a minute.
	if Now >= (Self.ShopSaidAt or 0) then
		Self.ShopSaidAt = Now + 60
		local Reasons, Count = {}, 0
		for Id in Self.SelectedShop do
			local Item = Self:ShopItem(Id)
			local Why
			if not Item then
				Why = "not in the shop list"
			elseif Item.owned == true then
				Why = "already owned"
			elseif Item.locked == true then
				Why = "locked"
			elseif Now < (Self.ShopBlocked[Id] or 0) then
				Why = "limit reached or refused, retrying later"
			elseif (tonumber(Item.cost) or 0) > Crests then
				Why = "needs " .. tostring(Item.cost) .. " crests, you have " .. tostring(Crests)
			else
				Why = "waiting"
			end
			Count += 1
			if Count <= 4 then
				table.insert(Reasons, tostring(Item and Item.name or Id) .. ": " .. Why)
			end
		end
		if Count > 0 then
			local Text = "Nothing to buy. " .. table.concat(Reasons, "; ")
			Self:DebugLog("shop: " .. Text)
			Self:Notify("Shop", Text, 8, "info")
		end
	end
	Self.ShopNext = Now + 20
end

function Suite.SaveDoorSpot(Self)
	local Character = Player.Character
	local Root = Character and Character:FindFirstChild("HumanoidRootPart")
	if not Root then
		Self:Notify("Boss Rush", "Character is not ready.", 5, "warn")
		return
	end
	Self.RushDoorSpot = Root.Position
	Self:SaveRaidSettings()
	Self:Notify("Boss Rush", "Saved this spot as the Gauntlet Spire door.", 5, "success")
end

-- Highest unlocked chapter in the menu the game sent (the Summit is the last one).
function Suite.RushChapter(Self)
	local Best
	local Menu = Self.RushMenu
	if Menu and type(Menu.chapters) == "table" then
		for Index, Chapter in Menu.chapters do
			if type(Chapter) == "table" and type(Chapter.id) == "number" and Chapter.open ~= false and (not Best or Chapter.id > Best) then
				Best = Chapter.id
			end
		end
	end
	return Best or 6
end

-- Auto Boss Rush: walk to the Gauntlet Spire door, hold the prompt, climb the last chapter, kill the boss, repeat.
function Suite.RushAutoTick(Self, Profile, AttackProfile)
	local Now = os.clock()
	local Root = Self.Root
	local Inside = Player:GetAttribute("Dungeon") == "BossRush"
	if Inside then
		Self.WasInRush = true
		Self.RushStarting = nil
		Self.RushMenuAt = nil
		local Record = Self:RaidFight(AttackProfile)
		if Record then
			Self.Status = string.format("Boss Rush: fighting %s (room %s/%s)", Record.Model.Name, tostring(Player:GetAttribute("RushRoom")), tostring(Player:GetAttribute("RushRooms")))
			return Record
		end
		Self:StopFollowing()
		Self.Status = "Boss Rush: inside, waiting for the boss (" .. tostring(Player:GetAttribute("RushState")) .. ")"
		return nil
	end
	if Self.WasInRush then
		Self.WasInRush = false
		Self.Target = nil
		Self.RushNextStart = Now + 4
		Self.RushStarting = nil
		Self.RushMenuAt = nil
		Self:StopMotion(false)
		Self.SettleUntil = Now + 2
		Self.RushRuns = (Self.RushRuns or 0) + 1
		Self.SpendBlock = false
		Self:DebugLog("rush: left the Spire, runs " .. Self.RushRuns)
	end
	Self:StopFollowing()
	Self.Target = nil
	if Now < (Self.RushNextStart or 0) then
		Self.Status = string.format("Boss Rush: next climb in %ds (runs %d)", math.ceil(Self.RushNextStart - Now), Self.RushRuns or 0)
		return nil
	end
	-- Crests are capped (5000): stop climbing, buy the ticked shop items, then carry on.
	if Self.Flags.RushSpend and next(Self.SelectedShop) ~= nil then
		local Crests = tonumber(Player:GetAttribute("Crests")) or 0
		if not Self.Spending and not Self.SpendBlock and Crests >= Self.CrestCap then
			Self.Spending = true
			Self.SpendSince = Now
			Self.ShopIdle = false
			Self.ShopBlocked = {}
			Self.ShopNext = 0
			Self:DebugLog("rush: " .. Crests .. " crests, buying from the shop before the next climb")
			Self:Notify("Boss Rush", "Crests are at " .. Crests .. ". Buying from Brannoc before the next climb.", 6, "success")
		end
		if Self.Spending then
			if Self.ShopIdle or Now - Self.SpendSince > 150 then
				Self.Spending = false
				Self.SpendBlock = true
				Self.RushStarting = nil
				Self:DebugLog("rush: shop buying finished, crests " .. tostring(Player:GetAttribute("Crests")) .. ", back to the Spire")
			else
				Self.Status = "Boss Rush: crests at the cap, buying from Brannoc (" .. tostring(Player:GetAttribute("Crests")) .. ")"
				return nil
			end
		end
	end
	local Start = Self.RushStarting
	if not Start then
		Start = {At = Now, Fired = 0, Sent = 0}
		Self.RushStarting = Start
		Self:DebugLog("rush: starting a new climb")
	end
	local Prompt, At = Self:FindKeywordPrompt({"enter the spire"}, Root.Position, 2)
	if Prompt and At then
		if not Self.RushDoorSpot or (Self.RushDoorSpot - At).Magnitude > 5 then
			Self.RushDoorSpot = At
			Self:SaveRaidSettings()
		end
	else
		At = Self.RushDoorSpot
		if typeof(At) ~= "Vector3" then
			At = Self:FindNamedPosition("gauntletspire")
		end
	end
	if typeof(At) ~= "Vector3" then
		Start.At = Now
		Self.Status = "Boss Rush: cannot find the Gauntlet Spire door. Stand at the door and press Save door spot here."
		return nil
	end
	local Range = Prompt and math.max(3, math.min(Prompt.MaxActivationDistance - 2, 10)) or 8
	if (At - Root.Position).Magnitude > Range then
		Start.At = Now
		Self.Status = "Boss Rush: going to the Gauntlet Spire door"
		Self:Travel(At, true)
		return nil
	end
	Self:StopMotion(false)
	if Now - Start.At > 60 then
		Self.RushStarting = nil
		Self.RushNextStart = Now + 10
		Self:Notify("Boss Rush", "The climb did not start. Turn on the debug log and send it to me.", 8, "warn")
		return nil
	end
	-- The floor menu is open: climb the last chapter.
	if Self.RushMenuAt and Now - Self.RushMenuAt < 30 then
		if Now - Start.Sent >= 3 and Self.RushRemote then
			Start.Sent = Now
			local Chapter = Self:RushChapter()
			Self:DebugLog("rush: sending start chapter " .. Chapter)
			pcall(function()
				Self.RushRemote:FireServer("start", Chapter, false)
			end)
		end
		Self.Status = "Boss Rush: climbing the Summit"
		return nil
	end
	if Prompt and Now - Start.Fired >= 5 then
		Start.Fired = Now
		FirePrompt(Prompt)
		Self:DebugLog("rush: held the door prompt")
	end
	Self.Status = "Boss Rush: waiting for the floor menu"
	return nil
end

function Suite.RaidProperName(Self)
	local Name = Self.RaidName
	Name = string.match(tostring(Name), "^%s*(.-)%s*$") or ""
	for Index, Known in {"Tidal", "Tempest", "Eclipse", "Inferno"} do
		if string.lower(Known) == string.lower(Name) then
			return Known
		end
	end
	return (string.gsub(string.lower(Name), "^%l", string.upper))
end

-- Start flow (taken from the game's own messages):
--   talk to the warden -> Townsfolk "raids" -> Raid "menu" -> Raid "start" <name> -> Raid "lobby" (20s) -> stand in the circle.
function Suite.RaidStart(Self, Root)
	local Now = os.clock()
	Self:StopFollowing()
	Self.Target = nil
	if not Self.Flags.RaidStart then
		Self.Status = "Auto Raid: waiting for you to start a raid"
		return nil
	end
	if Now < Self.RaidNextStart then
		Self.Status = string.format("Auto Raid: starting the next raid in %ds", math.ceil(Self.RaidNextStart - Now))
		return nil
	end
	local Start = Self.RaidStarting
	if not Start then
		Start = {At = Now, Talked = 0, Sent = 0, Opened = 0}
		Self.RaidStarting = Start
		Self:DebugLog("raid: starting a new raid")
	end
	local LobbyOpen = Self.RaidLobby ~= nil and Now - (Self.RaidLobbySeen or -1000) < 4
	-- A lobby is open (we started it, or someone else did): go and stand in the circle.
	if LobbyOpen then
		local Circle = Self.RaidCircleSpot
		if typeof(Circle) ~= "Vector3" then
			Circle = Self:FindNamedPosition("circle")
		end
		if typeof(Circle) ~= "Vector3" then
			Self:StopMotion(false)
			Self.Status = "Auto Raid: lobby open but no circle spot saved. Stand in the circle and press Save circle spot here."
			return nil
		end
		if (Circle - Root.Position).Magnitude > 3 then
			Self:Travel(Circle)
		end
		Self.Status = string.format("Auto Raid: standing in the circle, raid starts in %ss (%s)", tostring(Self.RaidLobby.endsIn), tostring(Self.RaidLobby.raid))
		return nil
	end
	local Spot, Prompt = Self:RaidNpcInfo(Root)
	if not Spot then
		Start.At = Now
		Self.Status = "Auto Raid: cannot find Warden Rhoswen Ashe. Stand next to her and press Save Rhoswen spot here."
		return nil
	end
	if (Spot - Root.Position).Magnitude > 14 then
		Start.At = Now
		Self.Status = "Auto Raid: going to Warden Rhoswen Ashe"
		Self:Travel(Spot, true)
		return nil
	end
	Self:StopMotion(false)
	if Now - Start.At > 60 then
		Self.RaidStarting = nil
		Self.RaidNextStart = Now + 10
		Self:Notify("Auto Raid", "The raid did not start. Turn on Remote spy, start one by hand and send me the log.", 9, "warn")
		return nil
	end
	-- The raid menu is open: the game already remembers the raid, so just press START RAID.
	if Self.RaidMenuAt and Now - Self.RaidMenuAt < 30 then
		if Now - Start.Sent >= 1.5 and Now >= (Start.NextScan or 0) then
			Start.NextScan = Now + 0.5
			if Self:ClickWords({"start raid"}) then
				Start.Sent = Now
				Self:DebugLog("raid: clicked START RAID")
			end
		end
		Self.Status = "Auto Raid: pressing START RAID"
		return nil
	end
	-- Dialogue: click RAIDS, or send it straight to the server.
	if Now - Start.Opened >= 1.2 and Now >= (Start.NextScan or 0) then
		Start.NextScan = Now + 0.4
		if Self:ClickWords({"raids"}) then
			Start.Opened = Now
			Self:DebugLog("raid: clicked RAIDS")
			Self.Status = "Auto Raid: chose Raids"
			return nil
		end
	end
	if Now - Start.Talked > 5 then
		Start.Talked = Now
		Prompt = Prompt or Self:FindKeywordPrompt(Self.RaidNpcWords, Root.Position, 4)
		if Prompt then
			FirePrompt(Prompt)
			Self.Status = "Auto Raid: talking to Warden Rhoswen Ashe"
			Self:DebugLog("raid: talked to the warden")
			task.delay(2.5, function()
				if not Self.Dead and Self.RaidStarting == Start and not (Self.RaidMenuAt and os.clock() - Self.RaidMenuAt < 30) and Self.TownsfolkRemote and Self.RaidNpcId then
					Self:DebugLog("raid: no RAIDS button clicked, sending raids directly")
					pcall(Self.TownsfolkRemote.FireServer, Self.TownsfolkRemote, "raids", Self.RaidNpcId)
				end
			end)
			return nil
		end
	end
	Self.Status = "Auto Raid: waiting for the raid menu"
	return nil
end

function Suite.RaidLeft(Self, Now)
	Self.RaidLeaveStart = nil
	Self.RaidLeaveFrom = nil
	Self.RaidNextExit = nil
	Self.RaidState = nil
	Self.RaidLobby = nil
	Self.RaidLobbySeen = nil
	Self.RaidMenuAt = nil
	Self.RaidStarting = nil
	Self.IgnoreCleared = Now + 70
	Self.RaidNextStart = Now + 3
	Self.Target = nil
	Self:StopMotion(false)
	Self.SettleUntil = Now + 2
	if Self.Flags.RaidRepeat then
		Self:Notify("Auto Raid", string.format("Left the raid. %d cleared so far. Starting the next one...", Self.RaidRuns), 5, "success")
	else
		Self:Notify("Auto Raid", "Raid finished. Auto Raid turned off because Repeat raids is off.", 6, "success")
		Self:Activate("Raid", false)
	end
end

-- The raid is cleared: use the exit portal (or a Leave / Claim / Continue button).
function Suite.RaidLeave(Self, Root)
	local Now = os.clock()
	Self:StopFollowing()
	Self.Target = nil
	Self.RaidLeaveStart = Self.RaidLeaveStart or Now
	Self.RaidLeaveFrom = Self.RaidLeaveFrom or Root.Position
	if (Self.WarpSeenAt and Self.WarpSeenAt > Self.RaidLeaveStart) or (Root.Position - Self.RaidLeaveFrom).Magnitude > 300 then
		Self:RaidLeft(Now)
		return nil
	end
	if Now < (Self.RaidNextExit or 0) then
		Self.Status = "Auto Raid: cleared, leaving"
		return nil
	end
	Self.RaidNextExit = Now + 4
	Self:ClickWords(Self.RaidLeaveWords)
	local Prompt, At = Self:FindKeywordPrompt(Self.RaidExitWords, Root.Position, 3)
	if Prompt then
		Self:RequestStream(At)
		Self:EnsureMotion()
		Self:MoveTo(At + Vector3.new(0, 3, 0))
		Self:StopMotion(false)
		FirePrompt(Prompt)
		Self.Status = "Auto Raid: cleared, using the exit"
		return nil
	end
	local Portal = Self:FindNamedPosition("portal")
	if Portal then
		Self:RequestStream(Portal)
		Self:EnsureMotion()
		Self:MoveTo(Portal + Vector3.new(0, 2, 0))
		Self:StopMotion(false)
		Self.Status = "Auto Raid: cleared, walking into the portal"
		return nil
	end
	Self.Status = "Auto Raid: cleared. I cannot find the exit portal."
	if os.clock() >= (Self.NextExitHint or 0) then
		Self.NextExitHint = os.clock() + 25
		Self:Notify("Auto Raid", "Raid cleared but I cannot find the exit portal. Leave by hand once, and run Print nearby interactables (Dungeon tab) next to the portal and paste the output.", 9, "warn")
	end
	return nil
end

function Suite.RaidTick(Self, Profile, AttackProfile)
	Self.PendingQuest = nil
	local Now = os.clock()
	local State = Self.RaidState
	local InRaid = State ~= nil and Now - (Self.RaidSeen or -1000) < 10
	if not InRaid then
		if Self.RaidLeaveStart then
			Self:RaidLeft(Now)
			if not Self.Flags.Farm then
				return nil
			end
		end
		return Self:RaidStart(Self.Root)
	end
	Self.RaidStarting = nil
	local Kind = State.state
	if Kind == "cleared" then
		return Self:RaidLeave(Self.Root)
	end
	Self.RaidLeaveStart = nil
	Self.RaidLeaveFrom = nil
	local Info = string.format("Auto Raid %s: wave %s/%s, %s left, %ss, runs %d", tostring(State.raid), tostring(State.wave), tostring(State.waves), tostring(State.left), tostring(State.timeLeft), Self.RaidRuns)
	if Kind == "wave" or Kind == "boss" then
		local Record = Self:RaidFight(AttackProfile)
		if Record then
			Self.Status = Info .. (Kind == "boss" and " | BOSS" or "")
			return Record
		end
		Self:StopFollowing()
		Self.Status = Info .. " | waiting for enemies"
		return nil
	end
	Self:StopFollowing()
	Self.Target = nil
	Self.Status = Info .. " | " .. tostring(Kind)
	return nil
end

-- Boss debug log -------------------------------------------------------------
function Suite.DebugLog(Self, Text)
	if Self.BossDebug then
		Self:SpyAdd(Text)
	end
end

function Suite.DebugStart(Self)
	if Self.DebugConnections then
		return
	end
	Self.SpyBegan = Self.SpyBegan or os.clock()
	Self.DebugConnections = {}
	local function Track(Connection)
		table.insert(Self.DebugConnections, Connection)
		table.insert(Self.Connections, Connection)
	end
	Track(Player.AttributeChanged:Connect(function(Name)
		if Name ~= "Mana" and Name ~= "PlaytimeSecs" and Name ~= "SG_Prestreams" and Name ~= "UnionReadyAt" then
			Self:DebugLog("player attr " .. Name .. " = " .. tostring(Player:GetAttribute(Name)))
		end
	end))
	local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if Remotes then
		for Index, Object in Remotes:GetDescendants() do
			if Object:IsA("RemoteEvent") then
				Track(Object.OnClientEvent:Connect(function(...)
					if os.clock() < (Self.DebugWindowUntil or 0) then
						local Count = (Self.DebugCounts[Object.Name] or 0) + 1
						Self.DebugCounts[Object.Name] = Count
						if Count <= 3 then
							Self:DebugLog("<- " .. Object.Name .. "  " .. Self:SerializeArgs(...))
						end
					end
				end))
			end
		end
	end
	Self:DebugLog("boss debug log started")
	Self:Notify("Boss debug", "Recording. Farm bosses until the no-damage problem happens, then press Copy debug log and paste it here.", 8, "success")
end

function Suite.DebugStop(Self)
	for Index, Connection in Self.DebugConnections or {} do
		Connection:Disconnect()
	end
	Self.DebugConnections = nil
	if Self.DebugModelConnection then
		Self.DebugModelConnection:Disconnect()
		Self.DebugModelConnection = nil
	end
	Self.DebugCharacter = nil
	Self.DebugTarget = nil
end

-- Called every tick with the current target: logs target changes, the boss's attributes and a status line every 2 seconds.
function Suite.DebugTick(Self, Target)
	if not Self.BossDebug or not Self.DebugConnections then
		return
	end
	local Now = os.clock()
	local Character = Player.Character
	if Character and Self.DebugCharacter ~= Character then
		Self.DebugCharacter = Character
		table.insert(Self.DebugConnections, Character.AttributeChanged:Connect(function(Name)
			Self:DebugLog("character attr " .. Name .. " = " .. tostring(Character:GetAttribute(Name)))
		end))
	end
	if Self.DebugTarget ~= Target then
		Self.DebugTarget = Target
		if Self.DebugModelConnection then
			Self.DebugModelConnection:Disconnect()
			Self.DebugModelConnection = nil
		end
		if Target then
			table.clear(Self.DebugCounts)
			Self.DebugWindowUntil = Now + 12
			local Attributes = {}
			for Key, Value in Target.Model:GetAttributes() do
				table.insert(Attributes, tostring(Key) .. "=" .. tostring(Value))
			end
			table.sort(Attributes)
			Self:DebugLog(string.format("TARGET %s id=%s hp=%.0f dist=%.0f attrs: %s", Target.Model.Name, tostring(Target.Id), Target.Humanoid.Health, (Target.Root.Position - Self.Root.Position).Magnitude, table.concat(Attributes, ", ")))
			local Model = Target.Model
			Self.DebugModelConnection = Model.AttributeChanged:Connect(function(Name)
				Self:DebugLog("target attr " .. Name .. " = " .. tostring(Model:GetAttribute(Name)))
			end)
		else
			Self:DebugLog("TARGET lost or killed")
		end
	end
	if Target and Now >= (Self.DebugNext or 0) then
		Self.DebugNext = Now + 2
		local Busy = false
		pcall(function()
			Busy = Self.Native.Combat.busy() == true
		end)
		Self:DebugLog(string.format("status hp=%.0f dist=%.0f gliding=%s busy=%s settle=%.1f slot=%s", Target.Humanoid.Health, (Target.Root.Position - Self.Root.Position).Magnitude, tostring(Self.Motion and Self.Motion.Gliding or false), tostring(Busy), math.max(0, Self.SettleUntil - Now), tostring(Self.Native.State.slot)))
	end
end

-- Boss watchdog: if you keep attacking a boss but its health does not go down, reconnect
-- (rebuild movement, re-stream the area) after "Boss no-damage reset" seconds, and print why.
function Suite.BossWatch(Self, Record)
	if Self.WatchTimeout <= 0 then
		Self.Watch = nil
		Self.DepthOverride = nil
		return
	end
	local Definition = Self.Native.Enemies.get(Record.Id)
	if not (Definition and Self:IsBoss(Definition, Record.Model)) then
		Self.Watch = nil
		Self.DepthOverride = nil
		return
	end
	local Now = os.clock()
	local Health = Record.Humanoid.Health
	local Watch = Self.Watch
	if not Watch or Watch.Record ~= Record then
		Self.Watch = {Record = Record, Health = Health, Since = Now, Last = Now, Resets = 0}
		Self.DepthOverride = nil
		return
	end
	if Self.Motion and Self.Motion.Gliding then
		Watch.Since = Now
		Watch.Last = Now
		return
	end
	local Gap = Now - Watch.Last
	if Gap > 1 then
		Watch.Since += Gap
	end
	Watch.Last = Now
	if Health < Watch.Health - 0.001 then
		Watch.Health = Health
		Watch.Since = Now
		Watch.Resets = 0
		Self.DepthOverride = nil
		return
	end
	if Health > Watch.Health then
		Watch.Health = Health
	end
	if Now - Watch.Since < Self.WatchTimeout then
		return
	end
	Watch.Resets += 1
	Watch.Since = Now
	local Attributes = {}
	for Key, Value in Record.Model:GetAttributes() do
		table.insert(Attributes, tostring(Key) .. "=" .. tostring(Value))
	end
	table.sort(Attributes)
	local Busy = false
	pcall(function()
		Busy = Self.Native.Combat.busy() == true
	end)
	local Report = string.format("%s took no damage for %.0fs (reset %d) | combat busy=%s warping=%s possessed=%s slot=%s distance=%.0f hp=%.0f | attributes: %s", Record.Model.Name, Self.WatchTimeout, Watch.Resets, tostring(Busy), tostring(Player:GetAttribute("Warping")), tostring(Player.Character and Player.Character:GetAttribute("Possessed")), tostring(Self.Native.State.slot), (Record.Root.Position - Self.Root.Position).Magnitude, Health, table.concat(Attributes, ", "))
	print("[Clover] " .. Report)
	Self:Notify("Boss watch", string.format("No damage to %s for %.0fs. Reconnecting (try %d). Details are in the console (F9).", Record.Model.Name, Self.WatchTimeout, Watch.Resets), 8, "warn")
	if Watch.Resets >= 2 then
		Self.DepthOverride = math.min(Self.Depth, 2)
	end
	Self:StopMotion(true)
	Self.SettleUntil = Now + 1.5
	Self.NextStream = 0
	Self:RequestStream(Record.Root.Position)
end

-- Auto Dungeon (The Starless Well) -----------------------------------------------
-- Built from a recorded run. The Well has three storeys (y about 1200, 1140, 1080) with a fixed layout:
-- enter at the well door, clear the mobs, take keys, open chests, pull levers, turn the mirrors, light the sockets with
-- the lantern (DungeonV2:FireServer("tool")), go down the stairs, kill the boss, press KEEP LOOTING, open the boss
-- chest and leave. Everything is driven by the game's own prompts and DungeonV2 messages.
Suite.DgWaypoints = {
	[1] = {Vector3.new(-39880, 1200, 40000), Vector3.new(-40000, 1200, 39900), Vector3.new(-40000, 1200, 39967), Vector3.new(-40150, 1200, 40024), Vector3.new(-39900, 1200, 39971)},
	[2] = {Vector3.new(-40000, 1140, 39884), Vector3.new(-40150, 1156, 40010), Vector3.new(-39960, 1140, 40044), Vector3.new(-39855, 1140, 39962)},
	[3] = {Vector3.new(-40024, 1080, 40100), Vector3.new(-39940, 1080, 40100), Vector3.new(-40000, 1078, 40010)}
}
local DgSkipWords = {"talk", "hint", "shop", "trade", "bye", "reset", "restart", "abandon", "give up"}
local DgLeaveWords = {"leave", "exit", "surface", "return", "outside"}

function Suite.HookDungeon(Self)
	if Self.DgHooked then
		return
	end
	local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local Remote = Remotes and Remotes:FindFirstChild("DungeonV2", true)
	if not Remote or not Remote:IsA("RemoteEvent") then
		return
	end
	Self.DgHooked = true
	Self.DgRemote = Remote
	table.insert(Self.Connections, Remote.OnClientEvent:Connect(function(Kind, A, B, C)
		if Self.Dead then
			return
		end
		local Now = os.clock()
		if Kind == "state" and type(A) == "table" then
			Self.DgState = A
			if type(A.goal) == "string" and A.goal ~= Self.DgGoalText then
				Self.DgGoalText = A.goal
				Self:DebugLog("dungeon goal: " .. A.goal)
			end
			if type(A.aim) == "string" and A.aim ~= Self.DgAimText then
				Self.DgAimText = A.aim
				Self:DebugLog("dungeon aim: " .. A.aim)
			end
			if type(A.tool) == "table" then
				local Seen = tostring(A.tool.id) .. "/" .. tostring(A.tool.target)
				if Seen ~= Self.DgToolText then
					Self.DgToolText = Seen
					local Fields = {}
					for Key, Value in A.tool do
						if type(Value) ~= "table" then
							table.insert(Fields, tostring(Key) .. "=" .. string.sub(tostring(Value), 1, 40))
						end
					end
					Self:DebugLog("dungeon tool: " .. Seen .. " | " .. table.concat(Fields, ", "))
				end
			end
		elseif Kind == "map" and type(A) == "table" then
			local Next = A.next
			if type(Next) == "table" and type(Next.x) == "number" and type(Next.z) == "number" then
				Self.DgNext = {Room = Next.room, Thing = Next.thing, Storey = Next.storey, Text = Next.text, X = Next.x, Z = Next.z}
				Self.DgNextBlocked = 0
				Self.DgAllowRead = false
				Self.DgNearSince = nil
				Self:DebugLog(string.format("dungeon next: room=%s thing=%s storey=%s x=%s z=%s | %s", tostring(Next.room), tostring(Next.thing), tostring(Next.storey), tostring(Next.x), tostring(Next.z), tostring(Next.text)))
			else
				Self.DgNext = nil
				Self:DebugLog("dungeon next: none")
			end
		elseif Kind == "read" then
			Self:DebugLog("dungeon read: " .. tostring(A) .. " | " .. tostring(B))
		elseif Kind == "open" and type(A) == "table" then
			Self.DgResultAt = nil
			if typeof(A.origin) == "Vector3" then
				Self.DgOrigin = A.origin
			end
			if typeof(A.back) == "Vector3" and typeof(Self.DgDoorSpot) ~= "Vector3" then
				Self.DgDoorSpot = A.back
			end
			Self:DebugLog("dungeon: opened " .. tostring(A.run))
		elseif Kind == "result" then
			Self.DgResultAt = Now
			Self:DebugLog("dungeon: boss result received")
		elseif Kind == "fx" then
			if A == "solved" then
				Self.DgSolvedAt = Now
			elseif A == "lanternOut" then
				Self.DgLanternOutAt = Now
				Self:DebugLog("dungeon: the lantern went out")
			end
		elseif Kind == "offer" then
			Self.DgOfferAt = Now
			Self:DebugLog("dungeon: the game offered a saved run")
		elseif Kind == "note" and type(A) == "string" then
			if string.find(A, "ward throws you back", 1, true) then
				Self.DgWardAt = Now
			end
			Self:DebugLog("dungeon note: " .. string.sub(A, 1, 80))
		end
	end))
end

function Suite.DgNextPosition(Self)
	local Next = Self.DgNext
	local Origin = Self.DgOrigin or Vector3.new(-40000, 1200, 40000)
	return Vector3.new(Origin.X + Next.X, Origin.Y - 60 * ((Next.Storey or 1) - 1), Origin.Z + Next.Z)
end

function Suite.SaveDgDoor(Self)
	local Root = Self.Root
	if not Root then
		Self:Notify("Auto Dungeon", "Character is not ready.", 5, "warn")
		return
	end
	Self.DgDoorSpot = Root.Position
	Self:Notify("Auto Dungeon", "Saved this spot as the Starless Well door.", 5, "success")
end

local function DgStorey(Root)
	local Y = Root.Position.Y
	return Y > 1170 and 1 or (Y > 1110 and 2 or 3)
end

function Suite.DgPrompts(Self, Force)
	local Now = os.clock()
	if Force or not Self.DgPromptCache or Now >= (Self.DgPromptExpires or 0) then
		local List = {}
		for Index, Object in workspace:GetDescendants() do
			if Object:IsA("ProximityPrompt") then
				table.insert(List, Object)
			end
		end
		Self.DgPromptCache = List
		Self.DgPromptExpires = Now + 2
	end
	return Self.DgPromptCache
end

-- Mode "work": every prompt that is not stairs or the exit. "down": Go down. "leave": exit words.
function Suite.DgChoose(Self, Root, Mode, MaxFlat)
	local Now = os.clock()
	local Best, BestAt, Cost
	local Candidates = {}
	for Index, Prompt in Self:DgPrompts() do
		if Prompt.Parent and Prompt.Enabled then
			local Action = string.lower(Prompt.ActionText)
			local At = PromptPosition(Prompt)
			if At and Action ~= "" and not Self:HasWord(Action, DgSkipWords) then
				local Delta = At - Root.Position
				local Flat = Vector3.new(Delta.X, 0, Delta.Z).Magnitude
				if math.abs(Delta.Y) < 25 and Flat < (MaxFlat or 450) then
					local Stairs = string.find(Action, "go down", 1, true) or string.find(Action, "go up", 1, true)
					local Leave = Self:HasWord(Action .. " " .. string.lower(Prompt.ObjectText), DgLeaveWords)
					local Reset = string.find(string.lower(Prompt.ObjectText), "reset", 1, true) ~= nil
					local Lore = Action == "read" or Action == "examine"
					local Fits = false
					if Mode == "work" then
						Fits = not Stairs and not Leave and not Reset and (not Lore or Self.DgAllowRead == true)
					elseif Mode == "down" then
						Fits = string.find(Action, "go down", 1, true) ~= nil
					elseif Mode == "up" then
						Fits = string.find(Action, "go up", 1, true) ~= nil
					elseif Mode == "leave" then
						Fits = Leave and not Stairs
					end
					if Fits and Now - (Self.DgUsed[Prompt] or -1000) > 25 then
						local Distance = Delta.Magnitude
						if not Cost or Distance < Cost then
							Best, BestAt, Cost = Prompt, At, Distance
						end
					end
				end
			end
		end
	end
	return Best, BestAt
end

-- Walks to the prompt and fires it. Returns true once it was fired.
function Suite.DgInteract(Self, Root, Prompt, At, Why)
	Self.DgLastGoal = (Why and string.sub(Why, 1, 6) == "stairs") and "down" or "prompt"
	Self.DgLastPrompt = Prompt
	local Range = math.max(3, math.min(Prompt.MaxActivationDistance - 2, 8))
	if (At - Root.Position).Magnitude > Range then
		Self.Status = "Auto Dungeon: going to " .. string.lower(Prompt.ActionText)
		Self:Travel(At, true)
		return false
	end
	Self:StopMotion(false)
	FirePrompt(Prompt)
	-- Retry a prompt after a minute (a door may need a key or a puzzle first), but only count it as progress once.
	Self.DgUsed[Prompt] = os.clock() + 35
	if not Self.DgSeen[Prompt] then
		Self.DgSeen[Prompt] = true
		Self.DgActions += 1
	end
	Self.Status = "Auto Dungeon: " .. string.lower(Prompt.ActionText)
	Self:DebugLog(string.format("dungeon: %s [%s] %s at %.0f,%.0f,%.0f", Why or "used", Prompt.ActionText, Prompt.ObjectText, At.X, At.Y, At.Z))
	return true
end

-- Closes the pop-up cards (read notes) and presses KEEP LOOTING after the boss. Never presses LEAVE.
function Suite.DgCard(Self)
	if os.clock() < (Self.DgNextCard or 0) then
		return false
	end
	local Gui = Player:FindFirstChildOfClass("PlayerGui")
	local Cards = Gui and Gui:FindFirstChild("DungeonKitCards")
	local Card = Cards and Cards:FindFirstChild("Card")
	local Primary = Card and Card:FindFirstChild("Primary")
	if not Primary or not Primary:IsA("GuiButton") or not EffectivelyVisible(Primary) then
		return false
	end
	local Label = ButtonLabel(Primary)
	if Label ~= "keep looting" and Label ~= "close" and Label ~= "ok" and Label ~= "continue" and Label ~= "claim" then
		return false
	end
	Self.DgNextCard = os.clock() + 1.2
	if not FireButton(Primary) then
		local X, Y = RawCenter(Primary)
		TapRaw(X, Y)
	end
	Self:DebugLog("dungeon: pressed " .. Label)
	Self.Status = "Auto Dungeon: " .. Label
	return true
end

function Suite.DgEnemy(Self, Root)
	Self:ScanOutsideEnemies()
	local Now = os.clock()
	local Best, Cost, BestBoss, BossCost
	for Model, Record in Self.Enemies do
		if Self:ValidEnemy(Record) and (Self.IgnoreEnemy[Record] or 0) < Now then
			local Delta = Record.Root.Position - Root.Position
			local Flat = Vector3.new(Delta.X, 0, Delta.Z).Magnitude
			if math.abs(Delta.Y) < 30 and Flat < 260 then
				local Definition = Self.Native.Enemies.get(Record.Id)
				local Boss = Definition ~= nil and Self:IsBoss(Definition, Model)
				if Boss then
					if not BossCost or Delta.Magnitude < BossCost then
						BestBoss, BossCost = Record, Delta.Magnitude
					end
				elseif not Cost or Delta.Magnitude < Cost then
					Best, Cost = Record, Delta.Magnitude
				end
			end
		end
	end
	return Best or BestBoss
end

function Suite.DgFight(Self, AttackProfile, Record)
	local Now = os.clock()
	if Self.FightRecord ~= Record then
		Self.FightRecord = Record
		Self.FightSince = Now
	elseif Now - Self.FightSince > 120 then
		Self.IgnoreEnemy[Record] = Now + 60
		Self.FightRecord = nil
		return nil
	end
	Self.Target = Record
	Self:RequestStream(Record.Root.Position)
	if not Self:EnsureMotion() then
		Self.Status = "Waiting for character movement control"
		return nil
	end
	Self.Motion.Target = Record
	Self.Motion.Profile = AttackProfile
	Self:MotionStep()
	return Record
end

-- The mirror puzzle: press the "Turn" prompts like an odometer until the game says "solved".
function Suite.DgTurnStep(Self, Root)
	local Turn = Self.DgTurn
	local Now = os.clock()
	if (Self.DgSolvedAt or 0) > Turn.Started then
		Self:DebugLog("dungeon: mirrors solved after " .. Turn.Step .. " steps")
		for Index, Prompt in Turn.Group do
			Self.DgUsed[Prompt] = Now + 300
		end
		Self.DgActions += 1
		Self.DgTurn = nil
		return
	end
	if Turn.Step > Turn.MaxSteps then
		Self:DebugLog("dungeon: mirrors not solved, giving up")
		for Index, Prompt in Turn.Group do
			Self.DgUsed[Prompt] = Now + 300
		end
		Self.DgTurn = nil
		return
	end
	if Now < Turn.Next then
		Self.Status = "Auto Dungeon: turning the mirrors (" .. Turn.Step .. ")"
		return
	end
	if #Turn.Queue == 0 then
		if Now - Turn.LastPress < 1.3 and Turn.Step > 0 then
			return
		end
		local N = Turn.Step
		local Index = 1
		table.insert(Turn.Queue, Turn.Group[1])
		local M = N + 1
		while M % 4 == 0 and Index < #Turn.Group do
			Index += 1
			table.insert(Turn.Queue, Turn.Group[Index])
			M = M // 4
		end
		Turn.Step += 1
	end
	local Prompt = Turn.Queue[1]
	if not Prompt or not Prompt.Parent then
		table.remove(Turn.Queue, 1)
		return
	end
	local At = PromptPosition(Prompt)
	if not At then
		table.remove(Turn.Queue, 1)
		return
	end
	if (At - Root.Position).Magnitude > 6 then
		Self:Travel(At, true)
		return
	end
	Self:StopMotion(false)
	FirePrompt(Prompt)
	table.remove(Turn.Queue, 1)
	Turn.LastPress = Now
	Turn.Next = Now + 0.7
end

function Suite.DgStartTurn(Self, Root, Prompt)
	local At = PromptPosition(Prompt)
	local Group = {}
	for Index, Other in Self:DgPrompts() do
		if Other.Parent and Other.Enabled and string.lower(Other.ActionText) == "turn" then
			local OtherAt = PromptPosition(Other)
			if OtherAt and (OtherAt - At).Magnitude < 70 and math.abs(OtherAt.Y - At.Y) < 10 then
				table.insert(Group, Other)
			end
		end
	end
	table.sort(Group, function(A, B)
		local PA, PB = PromptPosition(A), PromptPosition(B)
		if math.abs(PA.X - PB.X) > 1 then
			return PA.X < PB.X
		end
		return PA.Z < PB.Z
	end)
	local First = {}
	for Index, Item in Group do
		table.insert(First, Item)
	end
	Self.DgTurn = {Group = Group, Step = 1, Started = os.clock(), Next = 0, LastPress = 0, Queue = First, MaxSteps = 4 ^ #Group + 4}
	Self:DebugLog("dungeon: mirror puzzle with " .. #Group .. " turn prompts")
end

-- Lights a socket with the lantern when the game says it has a target.
function Suite.DgLantern(Self, Root)
	local State = Self.DgState
	local Tool = State and State.tool
	if type(Tool) ~= "table" or not Self.DgRemote then
		return false
	end
	local Target = Tool.target
	if type(Target) ~= "string" or Target == "" then
		return false
	end
	local Tries = Self.DgLanternTries[Target] or 0
	if Tries >= 3 or os.clock() < (Self.DgNextTool or 0) then
		return false
	end
	local Object = workspace:FindFirstChild(Target, true)
	local At
	if Object then
		if Object:IsA("BasePart") then
			At = Object.Position
		elseif Object:IsA("Model") then
			local Ok, Pivot = pcall(Object.GetPivot, Object)
			At = Ok and Pivot.Position or nil
		end
	end
	if not At and Self.DgNext and (Self.DgNext.Storey or 1) == DgStorey(Root) then
		local Pointer = Self:DgNextPosition()
		if (Pointer - Root.Position).Magnitude < 60 then
			At = Pointer
		end
	end
	if At and (At - Root.Position).Magnitude > 14 then
		Self.DgLastGoal = "next"
		Self.Status = "Auto Dungeon: going to " .. Target
		Self:Travel(At, true)
		return true
	end
	if not At then
		return false
	end
	Self:StopMotion(false)
	Self.DgLanternTries[Target] = Tries + 1
	Self.DgNextTool = os.clock() + 2.5
	Self.DgActions += 1
	pcall(Self.DgRemote.FireServer, Self.DgRemote, "tool")
	Self:DebugLog("dungeon: lantern used on " .. Target .. " (try " .. (Tries + 1) .. ")")
	Self.Status = "Auto Dungeon: lighting " .. Target
	return true
end

function Suite.DgDescribe(Self, Root)
	local Parts = {}
	for Index, Prompt in Self:DgPrompts() do
		if Prompt.Parent and Prompt.Enabled then
			local At = PromptPosition(Prompt)
			if At and (At - Root.Position).Magnitude < 90 then
				table.insert(Parts, string.format("%s/%s@%.0f", Prompt.ActionText, Prompt.ObjectText, (At - Root.Position).Magnitude))
			end
		end
	end
	local Count = 0
	for Model, Record in Self.Enemies do
		if Self:ValidEnemy(Record) then
			Count += 1
		end
	end
	local Near = {}
	for Index, Object in workspace:GetDescendants() do
		if Object:IsA("Humanoid") and Object.Parent and Object.Parent:IsA("Model") and not Players:GetPlayerFromCharacter(Object.Parent) then
			local Model = Object.Parent
			local Part = Model:FindFirstChild("HumanoidRootPart") or Model.PrimaryPart
			if Part and (Part.Position - Root.Position).Magnitude < 160 then
				table.insert(Near, string.format("%s[id=%s,hp=%.0f,in=%s]@%.0f", Model.Name, tostring(Model:GetAttribute("EnemyId")), Object.Health, tostring(Model.Parent and Model.Parent.Name), (Part.Position - Root.Position).Magnitude))
				if #Near >= 6 then
					break
				end
			end
		end
	end
	Self:DebugLog("dungeon: humanoids near: " .. (#Near > 0 and table.concat(Near, "; ") or "none"))
	Self:DebugLog(string.format("dungeon: at %.0f,%.0f,%.0f | enemies tracked %d | prompts near: %s", Root.Position.X, Root.Position.Y, Root.Position.Z, Count, table.concat(Parts, "; ", 1, math.min(#Parts, 16))))
end

function Suite.DungeonEnter(Self, Root)
	local Now = os.clock()
	Self:StopFollowing()
	Self.Target = nil
	-- The game offers CONTINUE / START OVER when a run is saved. Always start fresh so the floors begin in a known state.
	local Gui = Player:FindFirstChildOfClass("PlayerGui")
	local Cards = Gui and Gui:FindFirstChild("DungeonKitCards")
	local Card = Cards and Cards:FindFirstChild("Card")
	local Secondary = Card and Card:FindFirstChild("Secondary")
	if Self.DgOfferAt and Now - Self.DgOfferAt < 20 then
		if Secondary and Secondary:IsA("GuiButton") and EffectivelyVisible(Secondary) and ButtonLabel(Secondary) == "start over" and Now - (Self.DgNextCard or 0) > 1.2 then
			Self.DgNextCard = Now
			if not FireButton(Secondary) then
				local X, Y = RawCenter(Secondary)
				TapRaw(X, Y)
			end
			Self:DebugLog("dungeon: pressed START OVER")
		elseif Now - Self.DgOfferAt > 3 and Self.DgRemote and Now - (Self.DgStartSent or 0) > 6 then
			Self.DgStartSent = Now
			pcall(Self.DgRemote.FireServer, Self.DgRemote, "start", "StarlessWell", "fresh")
			Self:DebugLog("dungeon: sent start fresh")
		end
		Self.Status = "Auto Dungeon: starting a fresh run"
		return nil
	end
	if Now < (Self.DgNextEnter or 0) then
		Self.Status = string.format("Auto Dungeon: next run in %ds (runs %d)", math.ceil(Self.DgNextEnter - Now), Self.DgRuns or 0)
		return nil
	end
	local Prompt, At = Self:FindKeywordPrompt({"starless"}, Root.Position, 5)
	if Prompt and At then
		Self.DgDoorSpot = At
	else
		At = Self.DgDoorSpot
		if typeof(At) ~= "Vector3" then
			Self.Status = "Auto Dungeon: stand at the Starless Well door and press Save door spot here"
			return nil
		end
		if (At - Root.Position).Magnitude > 20 then
			Self.Status = "Auto Dungeon: going to the Starless Well door"
			Self:Travel(At, true)
			return nil
		end
		for Index, Other in Self:DgPrompts() do
			if Other.Parent and Other.Enabled and string.find(string.lower(Other.ActionText), "enter", 1, true) then
				local OtherAt = PromptPosition(Other)
				if OtherAt and (OtherAt - Root.Position).Magnitude < 25 then
					Prompt, At = Other, OtherAt
					break
				end
			end
		end
		if not Prompt then
			Self.Status = "Auto Dungeon: at the door spot but no Enter prompt found"
			return nil
		end
	end
	if (At - Root.Position).Magnitude > math.max(3, math.min(Prompt.MaxActivationDistance - 2, 8)) then
		Self.Status = "Auto Dungeon: going to the Starless Well door"
		Self:Travel(At, true)
		return nil
	end
	Self:StopMotion(false)
	if Now - (Self.DgFired or 0) > 4 then
		Self.DgFired = Now
		FirePrompt(Prompt)
		Self:DebugLog("dungeon: pressed Enter at the door")
	end
	Self.Status = "Auto Dungeon: entering the Starless Well"
	return nil
end

function Suite.DungeonReset(Self)
	Self.DgUsed = {}
	Self.DgSeen = {}
	Self.DgActions = 0
	Self.DgTurn = nil
	Self.DgLanternTries = {}
	Self.DgWp = nil
	Self.DgStoreyKey = nil
	Self.DgResultAt = nil
	Self.DgState = nil
	Self.DgNextTool = 0
	Self.DgPromptCache = nil
	Self.DgBlockStairsUntil = 0
	Self.DgWardAt = nil
	Self.DgSpotBlock = {}
	Self.DgGoalText = nil
	Self.DgAimText = nil
	Self.DgToolText = nil
	Self.DgMapTried = false
	Self.DgNext = nil
	Self.DgNextBlocked = 0
	Self.DgAllowRead = false
	Self.DgNearSince = nil
	Self.DgTryStairs = false
end

-- Auto Abyss: you enter the dungeon yourself. Then it kills every enemy in the room, picks a random card
-- when the game shows cards, and walks on to the next room (door / portal / stairs prompts).
local AbyssCardSkip = {"leave", "exit", "quit", "abandon", "give up", "reset", "restart", "map", "back"}

function Suite.AbyssCard(Self)
	local Now = os.clock()
	if Now < (Self.AbyssNextCard or 0) then
		return false
	end
	Self.AbyssNextCard = Now + 0.6
	local Gui = Player:FindFirstChildOfClass("PlayerGui")
	if not Gui then
		return false
	end
	local Options, Names = {}, {}
	for Index, Object in Gui:GetDescendants() do
		if Object:IsA("GuiButton") and EffectivelyVisible(Object) then
			local Path = string.lower(Object:GetFullName())
			if string.find(Path, "card", 1, true) then
				local Label = ButtonLabel(Object)
				if not Self:HasWord(Label, AbyssCardSkip) then
					table.insert(Options, Object)
					table.insert(Names, Object.Name .. "=" .. string.sub(Label, 1, 20))
				end
			end
		end
	end
	if #Options == 0 then
		Self.AbyssCardKey = nil
		return false
	end
	local Key = table.concat(Names, "|")
	if Self.AbyssCardKey ~= Key then
		Self.AbyssCardKey = Key
		Self:DebugLog("abyss: card buttons: " .. string.sub(Key, 1, 200))
		Self.AbyssCardAt = Now + 0.8 -- let the cards finish appearing
	end
	if Now < (Self.AbyssCardAt or 0) then
		Self.Status = "Auto Abyss: cards on screen"
		return true
	end
	local Pick = Options[math.random(1, #Options)]
	Self.AbyssNextCard = Now + 1.5
	if not FireButton(Pick) then
		local X, Y = RawCenter(Pick)
		TapRaw(X, Y)
	end
	Self:DebugLog("abyss: picked card " .. Pick:GetFullName())
	Self.Status = "Auto Abyss: picked a card"
	return true
end

-- After the floor is clear the exit door opens and you just walk through it. Look for door-like parts,
-- skip the one we came in by, and walk to the nearest one that we have not tried yet on this floor.
local AbyssDoorWords = {"door", "gate", "portal", "exit", "archway", "doorway", "stair", "descend"}

function Suite.AbyssGoDoor(Self, Root)
	local Now = os.clock()
	if not Self.AbyssDoorGoal and #Self.AbyssVisited >= 3 then
		return false -- three tries on this floor did not work: stop moving around and wait
	end
	if not Self.AbyssDoorGoal then
		if not Self.AbyssDoorCache or Now >= (Self.AbyssDoorExpires or 0) then
			Self.AbyssDoorExpires = Now + 2
			local List = {}
			local Skip = {}
			for Index, Name in {"Enemies", "NPCs", "Townsfolk", "RegionNPCs", "ClientFX", "Familiars"} do
				Skip[#Skip + 1] = workspace:FindFirstChild(Name)
			end
			for Index, Object in workspace:GetDescendants() do
				if Object:IsA("BasePart") and #List < 60 and not (Player.Character and Object:IsDescendantOf(Player.Character)) then
					local Text = string.lower(Object.Name .. " " .. (Object.Parent and Object.Parent.Name or ""))
					for Position, Word in AbyssDoorWords do
						if string.find(Text, Word, 1, true) then
							local Blocked = false
							for Place, Folder in Skip do
								if Folder and Object:IsDescendantOf(Folder) then
									Blocked = true
								end
							end
							if not Blocked then
								table.insert(List, Object)
							end
							break
						end
					end
				end
			end
			Self.AbyssDoorCache = List
		end
		local Best, Cost
		for Index, Part in Self.AbyssDoorCache do
			if Part.Parent then
				local At = Part.Position
				local Distance = (At - Root.Position).Magnitude
				local Behind = Self.AbyssFloorStart and (At - Self.AbyssFloorStart).Magnitude < 25
				local Tried = false
				for Place, Seen in Self.AbyssVisited do
					if (Seen - At).Magnitude < 12 then
						Tried = true
					end
				end
				-- Only doors in or next to this room (a far one is outside it, and the game throws you out of the dungeon).
				if not Behind and not Tried and Distance < 160 and (not Cost or Distance < Cost) then
					Best, Cost = Part, Distance
				end
			end
		end
		if not Best then
			return false
		end
		Self.AbyssDoorGoal = Best.Position
		Self.AbyssDoorSince = Now
		Self.AbyssDoorArrived = nil
		Self:DebugLog(string.format("abyss: heading to %s (collide %s, transparency %.1f, %.0f studs)", Best:GetFullName(), tostring(Best.CanCollide), Best.Transparency, Cost))
	end
	local Goal = Self.AbyssDoorGoal
	local Flat = Vector3.new(Goal.X - Root.Position.X, 0, Goal.Z - Root.Position.Z).Magnitude
	if Flat > 9 and Now - Self.AbyssDoorSince < 25 then
		if Now >= (Self.AbyssNextTravel or 0) then
			Self.AbyssNextTravel = Now + 0.5
			-- Stay at floor level and aim a little past the door, so we go through it instead of landing on top of it.
			local Floor = Self:Ground(Root.Position)
			local Level = Floor and Floor.Y or Root.Position.Y
			local Way = Vector3.new(Goal.X - Root.Position.X, 0, Goal.Z - Root.Position.Z)
			local Reach = math.min(Way.Magnitude + 6, 60)
			local Aim = Way.Magnitude > 0.01 and Way.Unit or Vector3.new(0, 0, -1)
			Self:MoveTo(Vector3.new(Root.Position.X + Aim.X * Reach, Level, Root.Position.Z + Aim.Z * Reach))
		end
		Self.Status = "Auto Abyss: walking through the next door"
		return true
	end
	Self.AbyssDoorArrived = Self.AbyssDoorArrived or Now
	if Now - Self.AbyssDoorArrived > 5 or Now - Self.AbyssDoorSince >= 25 then
		table.insert(Self.AbyssVisited, Goal)
		Self.AbyssDoorGoal = nil
		Self.AbyssDoorArrived = nil
	end
	Self.Status = "Auto Abyss: at the door, waiting for the next floor"
	return true
end

function Suite.AbyssTick(Self, Profile, AttackProfile)
	Self.PendingQuest = nil
	Self:CloseDialog()
	local Now = os.clock()
	local Root = Self.Root
	local Floor = Player:GetAttribute("AbyssFloor")
	local Where = Player:GetAttribute("Dungeon")
	if Floor == nil and (Where == nil or Where == "BossRush") then
		Self.AbyssInside = false
		Self.AbyssFloorSeen = nil
		Self.Target = nil
		Self:StopFollowing()
		Self.Status = "Auto Abyss: enter the Abyss yourself, then I take over"
		return nil
	end
	if not Self.AbyssInside then
		Self.AbyssInside = true
		Self:DungeonReset()
		Self.SettleUntil = Now + 2
		Self:DebugLog("abyss: inside, floor " .. tostring(Floor) .. ", dungeon " .. tostring(Where))
	end
	if Self.AbyssFloorSeen ~= Floor then
		Self.AbyssFloorSeen = Floor
		Self:DungeonReset()
		Self.AbyssIdleSince = nil
		Self.AbyssDumped = false
		Self.AbyssDoorGoal = nil
		Self.AbyssDoorArrived = nil
		Self.AbyssVisited = {}
		Self.AbyssDoorCache = nil
		Self.AbyssFloorStart = Root and Root.Position or nil
		Self:DebugLog("abyss: floor " .. tostring(Floor) .. ", goal " .. tostring(Player:GetAttribute("AbyssGoal")))
	end
	if Self:AbyssCard() then
		return nil
	end
	local Left = tonumber(Player:GetAttribute("AbyssLeft")) or 0
	-- Challenge floors (circle, wisp, levers, braziers ...) set AbyssGoal. They are done by hand: do nothing
	-- until the goal is gone again, then carry on with the card and the door.
	local Goal = tostring(Player:GetAttribute("AbyssGoal") or "")
	if Goal ~= "" then
		if Goal ~= Self.AbyssGoalSeen then
			Self.AbyssGoalSeen = Goal
			Self:DebugLog("abyss: challenge floor, waiting for you: " .. Goal)
		end
		Self:StopFollowing()
		Self.Target = nil
		Self.AbyssIdleSince = nil
		Self.Status = "Auto Abyss: challenge floor, finish it yourself (" .. string.sub(Goal, 1, 40) .. ")"
		return nil
	end
	Self.AbyssGoalSeen = nil
	local Record = Self:DgEnemy(Root)
	if Record then
		Self.AbyssIdleSince = nil
		local Fighting = Self:DgFight(AttackProfile, Record)
		if Fighting then
			Self.Status = string.format("Auto Abyss: floor %s, fighting %s (%d left)", tostring(Floor), Record.Model.Name, Left)
			return Fighting
		end
	end
	Self:StopFollowing()
	Self.Target = nil
	-- Floor clear: take the way on (doors, portals, then stairs), nearest first.
	for Index, Mode in {"work", "down"} do
		local Prompt, At = Self:DgChoose(Root, Mode, 450)
		if Prompt and At then
			Self.AbyssIdleSince = nil
			Self:DgInteract(Root, Prompt, At, Mode == "down" and "stairs" or "next room")
			return nil
		end
	end
	if Self:AbyssGoDoor(Root) then
		return nil
	end
	Self.AbyssIdleSince = Self.AbyssIdleSince or Now
	Self.Status = string.format("Auto Abyss: floor %s, %d left, nothing to do yet", tostring(Floor), Left)
	-- Stuck for a while: write down what is around so the logic can be fixed.
	if not Self.AbyssDumped and Now - Self.AbyssIdleSince > 6 then
		Self.AbyssDumped = true
		Self:DebugLog("abyss: idle on floor " .. tostring(Floor) .. ", left " .. Left .. ", goal " .. tostring(Player:GetAttribute("AbyssGoal")))
		local Count = 0
		for Index, Prompt in Self:DgPrompts(true) do
			if Prompt.Parent and Prompt.Enabled then
				local At = PromptPosition(Prompt)
				if At and (At - Root.Position).Magnitude < 200 then
					Count += 1
					if Count <= 14 then
						Self:DebugLog(string.format("abyss: prompt [%s] %s on %s, %.0f studs", Prompt.ActionText, Prompt.ObjectText, Prompt.Parent:GetFullName(), (At - Root.Position).Magnitude))
					end
				end
			end
		end
		local Near = {}
		local Seen = {}
		for Index, Part in workspace:GetPartBoundsInRadius(Root.Position, 70) do
			local Key = Part.Name .. "/" .. Part.ClassName
			if not Seen[Key] and #Near < 25 and not (Player.Character and Part:IsDescendantOf(Player.Character)) then
				Seen[Key] = true
				table.insert(Near, string.format("%s (%s) %.0f studs, size %.0fx%.0fx%.0f, collide %s, transp %.1f", Part:GetFullName(), Part.ClassName, (Part.Position - Root.Position).Magnitude, Part.Size.X, Part.Size.Y, Part.Size.Z, tostring(Part.CanCollide), Part.Transparency))
			end
		end
		for Index, Line in Near do
			Self:DebugLog("abyss: near " .. Line)
		end
		local Gui = Player:FindFirstChildOfClass("PlayerGui")
		local Shown = 0
		for Index, Object in Gui and Gui:GetDescendants() or {} do
			if Object:IsA("GuiButton") and EffectivelyVisible(Object) then
				Shown += 1
				if Shown <= 14 then
					Self:DebugLog("abyss: button " .. Object:GetFullName() .. " = " .. string.sub(ButtonLabel(Object), 1, 30))
				end
			end
		end
	end
	return nil
end

-- Auto health potion: starts when health is at or below PotionLow percent, keeps using potions until
-- health is back at PotionStop percent. The game's own hotbar button (Hotbar.Potion_Health, text "x27" = how many
-- are left) is pressed, so it always uses the potion you have equipped. The remote is UsePotion.
function Suite.PotionStep(Self)
	if Self.Dead or not Self.Flags.Potion then
		Self.PotionActive = false
		return
	end
	local Character = Player.Character
	local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
	if not Humanoid or Humanoid.Health <= 0 or Humanoid.MaxHealth <= 0 then
		return
	end
	local Ratio = Humanoid.Health / Humanoid.MaxHealth
	if not Self.PotionActive and Ratio <= Self.PotionLow / 100 then
		Self.PotionActive = true
		Self:DebugLog(string.format("potion: health %.0f%%, drinking until %d%%", Ratio * 100, Self.PotionStop))
	elseif Self.PotionActive and Ratio >= Self.PotionStop / 100 then
		Self.PotionActive = false
		Self:DebugLog(string.format("potion: health %.0f%%, stopped", Ratio * 100))
	end
	if not Self.PotionActive then
		return
	end
	local Now = os.clock()
	if Now < (Self.PotionNext or 0) then
		return
	end
	Self.PotionNext = Now + 1.2
	local Gui = Player:FindFirstChildOfClass("PlayerGui")
	local Hud = Gui and Gui:FindFirstChild("HUD")
	local Hotbar = Hud and Hud:FindFirstChild("Hotbar")
	local Button = Hotbar and Hotbar:FindFirstChild("Potion_Health")
	if Button and Button:IsA("GuiButton") then
		local Count = tonumber(string.match(ButtonLabel(Button), "(%d+)"))
		if Count == 0 then
			if not Self.PotionEmpty then
				Self.PotionEmpty = true
				Self:Notify("Potion", "No health potions left in the slot.", 6, "warn")
				Self:DebugLog("potion: none left")
			end
			Self.PotionNext = Now + 5
			return
		end
		Self.PotionEmpty = false
		if FireButton(Button) then
			Self:DebugLog(string.format("potion: pressed the potion button (%s), health %.0f%%", tostring(Count), Ratio * 100))
			return
		end
		local X, Y = RawCenter(Button)
		TapRaw(X, Y)
		Self:DebugLog("potion: tapped the potion button")
		return
	end
	-- No hotbar button found: send the message the game uses.
	local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local Remote = Remotes and Remotes:FindFirstChild("UsePotion")
	if Remote and Remote:IsA("RemoteEvent") then
		pcall(Remote.FireServer, Remote, "HealthPotionSupreme")
		Self:DebugLog("potion: sent UsePotion, health " .. string.format("%.0f%%", Ratio * 100))
	end
end

function Suite.DungeonTick(Self, Profile, AttackProfile)
	Self.PendingQuest = nil
	local Now = os.clock()
	local Root = Self.Root
	if not Self.DgUsed then
		Self:DungeonReset()
	end
	if Player:GetAttribute("Dungeon") ~= "StarlessWell" then
		if Self.DgWasInside then
			Self.DgWasInside = false
			Self.DgRuns = (Self.DgRuns or 0) + 1
			Self.DgNextEnter = Now + 5
			Self:DungeonReset()
			Self:StopMotion(false)
			Self.SettleUntil = Now + 2
			Self:DebugLog("dungeon: left the Well, runs " .. Self.DgRuns)
		end
		return Self:DungeonEnter(Root)
	end
	if not Self.DgWasInside then
		Self.DgWasInside = true
		Self:DungeonReset()
		Self.DgRunStart = Now
		Self.SettleUntil = Now + 2
	end
	if Self:DgCard() then
		return nil
	end
	if not Self.DgMapTried and Now - (Self.DgRunStart or Now) > 4 then
		Self.DgMapTried = true
		local Gui = Player:FindFirstChildOfClass("PlayerGui")
		local Banner = Gui and Gui:FindFirstChild("Dungeon")
		local Kit = Banner and Banner:FindFirstChild("KitBanner")
		local Bar = Kit and Kit:FindFirstChild("Bar")
		local MapButton = Bar and Bar:FindFirstChild("Map")
		if MapButton and MapButton:IsA("GuiButton") then
			if not FireButton(MapButton) then
				local X, Y = RawCenter(MapButton)
				TapRaw(X, Y)
			end
			Self:DebugLog("dungeon: pressed the Map button")
			return nil
		end
		Self:DebugLog("dungeon: Map button not found")
	end
	local Record = Self:DgEnemy(Root)
	if Record then
		Self.DgIdleSince = nil
		local Fighting = Self:DgFight(AttackProfile, Record)
		if Fighting then
			Self.Status = "Auto Dungeon: fighting " .. Record.Model.Name
			return Fighting
		end
	end
	Self:StopFollowing()
	Self.Target = nil
	if Self.DgTurn then
		Self:DgTurnStep(Root)
		return nil
	end
	local Storey = DgStorey(Root)
	local Key = tostring(Storey)
	if Self.DgStoreyKey ~= Key then
		Self.DgStoreyKey = Key
		Self.DgWp = {Index = 1, Passes = 0, PassActions = Self.DgActions, Since = Now, Done = false}
		Self.DgPromptCache = nil
		Self:DebugLog("dungeon: storey " .. Storey)
	end
	local Wp = Self.DgWp
	if Self.DgWardAt and Now - Self.DgWardAt < 3 then
		Self.DgWardAt = nil
		Self.DgWardHits = (Self.DgWardHits or 0) + 1
		if Self.DgLastGoal == "down" then
			Wp.Done = false
			Wp.Index = 1
			Wp.Passes = 0
			Wp.PassActions = Self.DgActions
			Self.DgBlockStairsUntil = Now + 90
			Self.DgTryStairs = false
			Self:DebugLog("dungeon: the stairs are still closed, looking for what opens them")
		elseif Self.DgLastGoal == "prompt" and Self.DgLastPrompt then
			Self.DgUsed[Self.DgLastPrompt] = Now + 120
			Self:DebugLog("dungeon: a ward blocks [" .. tostring(Self.DgLastPrompt.ActionText) .. "] " .. tostring(Self.DgLastPrompt.ObjectText) .. ", trying other things first")
		elseif Self.DgLastGoal == "next" then
			Self.DgNextBlocked = Now + 20
			Self:DebugLog("dungeon: a ward is in the way of the next objective, exploring for 20s")
		elseif Self.DgLastGoal == "spot" then
			Self:DebugLog("dungeon: a ward blocks spot " .. tostring(Wp.Index) .. ", skipping it for 3 minutes")
			Self.DgSpotBlock[Storey * 100 + Wp.Index] = Now + 180
			Wp.Index += 1
		end
	end
	if Now - (Self.DgDescribed or 0) > 20 then
		Self.DgDescribed = Now
		Self:DgDescribe(Root)
	end
	-- After the boss: keep looting, open the chests, then the exit.
	if Self.DgResultAt then
		local Prompt, At = Self:DgChoose(Root, "work", 200)
		if Prompt then
			Self:DgInteract(Root, Prompt, At, "loot")
			Self.DgIdleSince = nil
			return nil
		end
		Prompt, At = Self:DgChoose(Root, "leave", 450)
		if Prompt then
			Self:DgInteract(Root, Prompt, At, "leave")
			return nil
		end
		Self.DgIdleSince = Self.DgIdleSince or Now
		Self.Status = "Auto Dungeon: boss done, looking for the exit"
		if Now - Self.DgIdleSince > 30 and Now - (Self.DgNotified or 0) > 120 then
			Self.DgNotified = Now
			Self:Notify("Auto Dungeon", "The boss is done but I cannot find the exit door. Stand next to it, press Scan surroundings on Home, and send me the report.", 10, "warn")
		end
		return nil
	end
	-- Mirrors / levers / keys / chests / sockets in reach.
	if Self:DgLantern(Root) then
		return nil
	end
	local Prompt, At = Self:DgChoose(Root, "work", 140)
	if Prompt then
		Self.DgIdleSince = nil
		Self.DgNearSince = nil
		Self.DgTryStairs = false
		if string.lower(Prompt.ActionText) == "turn" then
			Self:DgStartTurn(Root, Prompt)
			return nil
		end
		Self:DgInteract(Root, Prompt, At, "used")
		return nil
	end
	-- The game's own pointer to the next objective of this storey.
	local Next = Self.DgNext
	if Next and (Next.Storey or Storey) == Storey and Now >= (Self.DgNextBlocked or 0) then
		local Pointer = Self:DgNextPosition()
		local Delta = Pointer - Root.Position
		if Vector3.new(Delta.X, 0, Delta.Z).Magnitude > 18 or math.abs(Delta.Y) > 20 then
			Self.DgLastGoal = "next"
			Self.DgNearSince = nil
			Self.Status = string.format("Auto Dungeon: going to %s (%s)", tostring(Next.Room), tostring(Next.Thing))
			Self:Travel(Pointer, true)
			return nil
		end
		-- At the pointer and nothing to press: look around, then allow the lore plaques.
		Self.DgNearSince = Self.DgNearSince or Now
		if Now - Self.DgNearSince > 10 and not Self.DgAllowRead then
			Self.DgAllowRead = true
			Self:DebugLog("dungeon: nothing to press at the pointer, allowing plaques")
		end
		if Now - Self.DgNearSince < 25 then
			Self.Status = string.format("Auto Dungeon: at %s (%s), looking around", tostring(Next.Room), tostring(Next.Thing))
			return nil
		end
	end
	-- Stairs: when the pointer says the next objective is on another storey, or after a quiet pass.
	local Direction
	if Next and (Next.Storey or Storey) > Storey then
		Direction = "down"
	elseif Next and (Next.Storey or Storey) < Storey then
		Direction = "up"
	elseif Self.DgTryStairs and Storey < 3 then
		Direction = "down"
	end
	if Direction and Now >= (Self.DgBlockStairsUntil or 0) then
		local Stairs, StairsAt = Self:DgChoose(Root, Direction, 500)
		if Stairs then
			Self:DgInteract(Root, Stairs, StairsAt, "stairs " .. Direction)
			return nil
		end
	end
	-- Otherwise explore the known spots of this storey.
	local List = Suite.DgWaypoints[Storey]
	if List then
		if Now < (Wp.WaitUntil or 0) then
			Self.Status = "Auto Dungeon: nothing left to do here, waiting"
			return nil
		end
		local Spot = List[Wp.Index]
		if Spot and Now < (Self.DgSpotBlock[Storey * 100 + Wp.Index] or 0) then
			Wp.Index += 1
			return nil
		end
		if Spot then
			if (Spot - Root.Position).Magnitude > 12 then
				Self.DgLastGoal = "spot"
				Self.Status = string.format("Auto Dungeon: storey %d, checking spot %d/%d", Storey, Wp.Index, #List)
				Self:Travel(Spot, true)
				Wp.Arrived = nil
				return nil
			end
			Wp.Arrived = Wp.Arrived or Now
			if Now - Wp.Arrived < 1.5 then
				Self.DgPromptCache = nil
				Self.Status = "Auto Dungeon: looking around"
				return nil
			end
			Wp.Index += 1
			Wp.Arrived = nil
			return nil
		end
		-- Finished a pass over every spot of this storey.
		Wp.Passes += 1
		Wp.Index = 1
		if Self.DgActions == Wp.PassActions then
			Wp.WaitUntil = Now + 15
			Self.DgAllowRead = true
			Self.DgTryStairs = true
			Self:DebugLog("dungeon: storey " .. Storey .. ": nothing new on a full pass")
		end
		Wp.PassActions = Self.DgActions
		return nil
	end
	Self.DgIdleSince = Self.DgIdleSince or Now
	Self.Status = "Auto Dungeon: waiting for the boss"
	return nil
end

-- Auto Devil Union ---------------------------------------------------------------
-- The game: choose the Devil slot (the hotbar face), then use Z/X/C/V, each one is a union. A transformation sets the
-- player attribute DevilForm until it ends. When it has ended and the cooldown is over, transform again.
local UnionKeys = {"Z", "X", "C", "V"}

local function UnionKeyData(Name)
	for Index, Skill in SkillKeys do
		if Skill.Name == Name then
			return Skill
		end
	end
end

function Suite.UnionPress(Self, Key)
	local Mode = Self:InputMode()
	if Mode ~= "Keyboard" then
		local Gui = Player:FindFirstChildOfClass("PlayerGui")
		local Holder = Gui and Gui:FindFirstChild("TouchControls")
		local Button = Holder and Holder:FindFirstChild("Move" .. Key)
		if Button and Button:IsA("GuiButton") and EffectivelyVisible(Button) then
			local Label = ButtonLabel(Button)
			if Label == "" or Label == "—" or Label == "-" then
				return false, "empty slot"
			end
			if not FireButton(Button) then
				local X, Y = RawCenter(Button)
				TapRaw(X, Y)
			end
			return true, Label
		end
	end
	local Skill = UnionKeyData(Key)
	if not Skill then
		return false, "no key"
	end
	task.spawn(SendKey, true, Skill)
	task.delay(0.05, SendKey, false, Skill)
	return true, Key
end

function Suite.UnionStep(Self, Root, Humanoid)
	if not Self.Flags.Union or Self.UnionRunning or Self.Dead then
		return
	end
	if Player:GetAttribute("DevilForm") ~= nil then
		Self.UnionWasActive = true
		return
	end
	if not Root or not Humanoid or Humanoid.Health <= 0 or not Self.Native.State.profile then
		return
	end
	if GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox() ~= nil or Player:GetAttribute("InCreation") ~= false or Player:GetAttribute("Warping") == true or Player.Character:GetAttribute("Possessed") == true or Player:GetAttribute("Travelling") ~= nil then
		return
	end
	local Now = os.clock()
	if Now < (Self.UnionNext or 0) or Self.Native.Combat.busy() or Now < (Self.SettleUntil or 0) then
		return
	end
	if Self.UnionWasActive then
		Self.UnionWasActive = false
		Self:DebugLog("union: the transformation ended")
	end
	-- The game keeps a ready time in UnionReadyAt. Use it only when it looks like a real time just ahead of now.
	local Ready = Player:GetAttribute("UnionReadyAt")
	if type(Ready) == "number" then
		local Remaining = Ready - workspace:GetServerTimeNow()
		if Remaining > 0.5 and Remaining < 1500 and Now >= (Self.UnionForceAt or 0) then
			Self.UnionNext = Now + math.min(Remaining + 0.5, 30)
			Self.UnionForceAt = Now + 90
			Self.UnionCooldown = Remaining
			return
		end
	end
	local State = Self.Native.State
	local Previous = State.slot
	local DevilSlot
	for Index, Name in {"Devil", "Demon", "Union", "Spirit", "Beast"} do
		if pcall(State.selectSlot, Name) or State.slot == Name then
			DevilSlot = Name
			break
		end
	end
	if not DevilSlot then
		for Key, Value in pairs(State) do
			if type(Value) == "string" and string.find(string.lower(Value), "devil", 1, true) then
				DevilSlot = Value
				break
			end
		end
	end
	Self.UnionRunning = true
	task.spawn(function()
		local Ok, Err = pcall(function()
			if DevilSlot and State.slot ~= DevilSlot then
				pcall(Self.Native.Combat.selectSlot, DevilSlot)
				local WaitUntil = os.clock() + 1.2
				while os.clock() < WaitUntil and not Self.Dead and State.slot ~= DevilSlot do
					task.wait(0.1)
				end
			end
			if Self.Dead or Player:GetAttribute("DevilForm") ~= nil then
				return
			end
			local StartIndex = Self.UnionKeyIndex or 1
			for Offset = 0, #UnionKeys - 1 do
				local Index = (StartIndex + Offset - 1) % #UnionKeys + 1
				local Key = UnionKeys[Index]
				local Pressed, Detail = Self:UnionPress(Key)
				if Pressed then
					Self:DebugLog("union: pressed " .. Key .. " (" .. tostring(Detail) .. ")")
					task.wait(0.6)
					if Player:GetAttribute("DevilForm") ~= nil then
						Self.UnionKeyIndex = Index % #UnionKeys + 1
						Self:DebugLog("union: transformed with " .. Key)
						break
					end
				end
			end
			if Player:GetAttribute("DevilForm") == nil then
				local Left = tonumber(Player:GetAttribute("UnionReadyAt"))
				local Wait = Left and (Left - workspace:GetServerTimeNow()) or 0
				if Wait > 1 and Wait < 1500 then
					Self.UnionNext = os.clock() + math.min(Wait + 0.5, 30)
					Self.UnionCooldown = Wait
				else
					Self.UnionNext = os.clock() + 12
					Self.UnionCooldown = nil
				end
			else
				Self.UnionCooldown = nil
			end
		end)
		if not Ok then
			Self:DebugLog("union error: " .. tostring(Err))
		end
		if not Self.Dead and type(Previous) == "string" and Previous ~= "" and Previous ~= DevilSlot and State.slot ~= Previous then
			pcall(Self.Native.Combat.selectSlot, Previous)
		end
		Self.UnionRunning = false
	end)
end

function Suite.Step(Self)
	if Self.Dead then
		return
	end
	Self:AntiAfkStep()
	Self:PotionStep()
	Self:ShopStep()
	Self:LearnCheck()
	Self:ButtonWatchStep()
	Self:RushWindowStep()
	Self:LoadNative()
	Self:TrackWorld()
	if not Self.NativeReady then
		Self.Status = Self.NativeStatus
		return
	end
	Self:HookRaid()
	Self:HookRush()
	Self:HookDungeon()
	Self:LoadKnownTargets()
	Self:LoadSkillButtons()
	if not Self.DefaultLoaded then
		Self.DefaultLoaded = true
		pcall(Self.LoadDefaultConfig, Self)
	end
	local Character = Player.Character
	local Root = Character and Character:FindFirstChild("HumanoidRootPart")
	local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
	local Alive = Character ~= nil and Character.Parent ~= nil and Root ~= nil and Humanoid ~= nil and Humanoid.Health > 0
	Self.Character = Character
	Self.Root = Root
	Self.Humanoid = Humanoid
	if not Alive then
		Self.WasAlive = false
		Self:StopMotion(false)
		Self.Target = nil
		Self.PendingQuest = nil
		Self.Watch = nil
		Self.DepthOverride = nil
		Self.FightRecord = nil
		Self.Status = "Waiting for character"
		return
	end
	if not Self.WasAlive then
		Self.WasAlive = true
		Self.SettleUntil = os.clock() + 2
	end
	if os.clock() >= (Self.NextRefresh or 0) then
		Self.NextRefresh = Self.TargetsPublished and (os.clock() + 10) or (os.clock() + 2)
		pcall(Self.RefreshTargets, Self)
	end
	local Profile = Self.Native.State.profile
	if not Profile then
		Self:StopMotion(false)
		Self.Status = "Waiting for player profile"
		return
	end
	Self:UnionStep(Root, Humanoid)
	local Now = os.clock()
	local Busy = GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox() ~= nil or Player:GetAttribute("InCreation") ~= false or Player:GetAttribute("Warping") == true or Character:GetAttribute("Possessed") == true or Player:GetAttribute("Travelling") ~= nil or Now < Self.SettleUntil
	if Busy then
		Self.Paused = true
		Self.Target = nil
		Self.PendingQuest = nil
		Self.Watch = nil
		Self.DepthOverride = nil
		Self.FightRecord = nil
		if Self.Motion then
			Self.Motion.Target = nil
			Self.Motion.Profile = nil
			Self.Motion.Aim = nil
			Self:MotionStep()
		end
		Self.Status = Player:GetAttribute("Travelling") ~= nil and "Travelling between kingdoms" or (Player:GetAttribute("Warping") == true and "Warping" or "Waiting for active gameplay")
		return
	end
	Self.Paused = false
	local AttackProfile = Self:AttackProfile()
	local Target
	if Self.Flags.Farm then
		if Self.Mode == "Bosses" then
			Target = Self:BossTick(Profile, AttackProfile)
		elseif Self.Mode == "BossRush" then
			Target = Self:BossRushTick(Profile, AttackProfile)
		elseif Self.Mode == "Raid" then
			Target = Self:RaidTick(Profile, AttackProfile)
		elseif Self.Mode == "Dungeon" then
			Target = Self:DungeonTick(Profile, AttackProfile)
		elseif Self.Mode == "Abyss" then
			Target = Self:AbyssTick(Profile, AttackProfile)
		elseif Self.Mode == "Quest" then
			Target = Self:SelectedTick(Profile, AttackProfile, Self.SelectedBosses, "bosses")
		else
			Target = Self:SelectedTick(Profile, AttackProfile, Self.SelectedMobs, "mobs")
		end
	else
		Self:StopMotion(true)
		Self.Target = nil
		Self.Watch = nil
		Self.DepthOverride = nil
		Self.FightRecord = nil
		if Self.Flags.Chests then
			Self:ChestTick(Root)
			Self.Status = "Auto Chests active"
		else
			Self.Status = "Automation off"
		end
	end
	Self:DebugTick(Target)
	if Target and AttackProfile then
		Self:BossWatch(Target)
		if Self:EnsureWeapon(Profile) then
			Self:UseSkills(Target, Root, AttackProfile)
			Self:Attack(Target, Root, AttackProfile)
		end
		return
	end
	Self.Watch = nil
	Self.DepthOverride = nil
	Self.FightRecord = nil
	if Self.Flags.Aura and AttackProfile then
		local Radius = Profile.Projectile and math.min(Profile.Range, Self.AutoAimRange) or (12 * AttackProfile.Reach)
		local Nearby = Self:FindAnyEnemy(Root.Position, Radius, false)
		if Nearby and Self:EnsureWeapon(Profile) then
			Self:UseSkills(Nearby, Root, AttackProfile)
			Self:Attack(Nearby, Root, AttackProfile)
			return
		end
	end
	if Self.Flags.Farm then
		Self.CombatStatus = "Waiting for target"
	elseif Self.Flags.Aura then
		Self.CombatStatus = "Aura idle"
	else
		Self.CombatStatus = "Aura off"
	end
end

local function BuildGui()
	local CoreGui = game:GetService("CoreGui")
	local TweenService = game:GetService("TweenService")
	local Parent = CoreGui
	pcall(function()
		if gethui then
			local Candidate = gethui()
			if Candidate then
				Parent = Candidate
			end
		end
	end)
	local Existing = Parent:FindFirstChild("CloverSuiteGui")
	if Existing then
		Existing:Destroy()
	end
	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = "CloverSuiteGui"
	ScreenGui.ResetOnSpawn = false
	ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ScreenGui.IgnoreGuiInset = true
	ScreenGui.Parent = Parent

	local Palette = {
		Backdrop = Color3.fromRGB(16, 19, 25),
		Surface = Color3.fromRGB(23, 27, 36),
		SurfaceAlt = Color3.fromRGB(30, 35, 47),
		SurfaceHover = Color3.fromRGB(36, 42, 56),
		Border = Color3.fromRGB(45, 53, 70),
		Accent = Color3.fromRGB(76, 175, 118),
		AccentSoft = Color3.fromRGB(33, 66, 49),
		Warn = Color3.fromRGB(224, 168, 66),
		Danger = Color3.fromRGB(214, 88, 88),
		Text = Color3.fromRGB(236, 240, 247),
		Muted = Color3.fromRGB(142, 152, 171),
		Track = Color3.fromRGB(44, 51, 66)
	}

	local function Corner(InstanceObject, Radius)
		local Object = Instance.new("UICorner")
		Object.CornerRadius = UDim.new(0, Radius)
		Object.Parent = InstanceObject
		return Object
	end

	local function Stroke(InstanceObject, Color, Thickness)
		local Object = Instance.new("UIStroke")
		Object.Color = Color or Palette.Border
		Object.Thickness = Thickness or 1
		Object.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		Object.Parent = InstanceObject
		return Object
	end

	local function Padding(InstanceObject, Top, Right, Bottom, Left)
		local Object = Instance.new("UIPadding")
		Object.PaddingTop = UDim.new(0, Top)
		Object.PaddingRight = UDim.new(0, Right or Top)
		Object.PaddingBottom = UDim.new(0, Bottom or Top)
		Object.PaddingLeft = UDim.new(0, Left or Right or Top)
		Object.Parent = InstanceObject
		return Object
	end

	local function MakeDraggable(Handle, Target, OnMoved)
		local Dragging = false
		local DragInput, StartInput, StartPos
		Handle.InputBegan:Connect(function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType.Touch then
				Dragging = true
				StartInput = Input.Position
				StartPos = Target.Position
				DragInput = Input
				Input.Changed:Connect(function()
					if Input.UserInputState == Enum.UserInputState.End then
						Dragging = false
					end
				end)
			end
		end)
		Handle.InputChanged:Connect(function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType.Touch then
				DragInput = Input
			end
		end)
		UserInputService.InputChanged:Connect(function(Input)
			if Dragging and Input == DragInput then
				local Delta = Input.Position - StartInput
				Target.Position = UDim2.new(StartPos.X.Scale, StartPos.X.Offset + Delta.X, StartPos.Y.Scale, StartPos.Y.Offset + Delta.Y)
				if OnMoved then
					OnMoved(Target.Position)
				end
			end
		end)
	end

	-- Status overlay
	local StatusLabel = Instance.new("TextLabel")
	StatusLabel.Name = "StatusOverlay"
	StatusLabel.Size = UDim2.new(0, 320, 0, 74)
	StatusLabel.Position = UDim2.new(0.5, -160, 0, 12)
	StatusLabel.BackgroundColor3 = Palette.Backdrop
	StatusLabel.BackgroundTransparency = 0.14
	StatusLabel.TextColor3 = Palette.Text
	StatusLabel.TextSize = 12
	StatusLabel.Font = Enum.Font.GothamMedium
	StatusLabel.TextWrapped = true
	StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
	StatusLabel.TextYAlignment = Enum.TextYAlignment.Top
	StatusLabel.Text = "Starting..."
	StatusLabel.Visible = false
	StatusLabel.Parent = ScreenGui
	Corner(StatusLabel, 8)
	Stroke(StatusLabel, Palette.Border, 1)
	Padding(StatusLabel, 8, 10, 8, 10)
	Suite.StatusLabel = StatusLabel

	-- Floating launcher button (remembers its position across reloads)
	local LauncherFile = "CloverAdventure/launcher.json"
	local function LoadLauncherPos()
		if type(Preferences) == "table" and typeof(Preferences.LauncherPos) == "UDim2" then
			return Preferences.LauncherPos
		end
		if Suite:ConfigFiles() then
			local Ok, Exists = pcall(isfile, LauncherFile)
			if Ok and Exists then
				local Read, Raw = pcall(readfile, LauncherFile)
				if Read and type(Raw) == "string" then
					local DecodedOk, Data = pcall(HttpService.JSONDecode, HttpService, Raw)
					if DecodedOk and type(Data) == "table" and type(Data.X) == "number" and type(Data.Y) == "number" then
						return UDim2.new(0, Data.X, 0, Data.Y)
					end
				end
			end
		end
		return UDim2.new(0, 16, 0.5, -22)
	end
	local function SaveLauncherPos(Pos)
		Suite.LauncherPos = Pos
		if Suite:ConfigPrepare() then
			pcall(writefile, LauncherFile, HttpService:JSONEncode({X = Pos.X.Offset, Y = Pos.Y.Offset}))
		end
	end
	local InitialLauncherPos = LoadLauncherPos()
	Suite.LauncherPos = InitialLauncherPos

	local Launcher = Instance.new("TextButton")
	Launcher.Name = "Launcher"
	Launcher.Size = UDim2.new(0, 116, 0, 38)
	Launcher.Position = InitialLauncherPos
	Launcher.BackgroundColor3 = Palette.Surface
	Launcher.TextColor3 = Palette.Text
	Launcher.TextSize = 13
	Launcher.Font = Enum.Font.GothamBold
	Launcher.Text = "Clover Suite"
	Launcher.AutoButtonColor = true
	Launcher.Parent = ScreenGui
	Corner(Launcher, 10)
	Stroke(Launcher, Palette.Accent, 1.5)
	Suite.Launcher = Launcher

	-- Main window
	local Window = Instance.new("Frame")
	Window.Name = "MainWindow"
	Window.Size = UDim2.new(0, 540, 0, 376)
	Window.Position = UDim2.new(0.5, -270, 0.5, -188)
	Window.BackgroundColor3 = Palette.Backdrop
	Window.BorderSizePixel = 0
	Window.ClipsDescendants = true
	Window.Visible = Suite.WindowVisible
	Window.Parent = ScreenGui
	Corner(Window, 12)
	Stroke(Window, Palette.Border, 1.2)

	local function ClampWindow()
		local Camera = workspace.CurrentCamera
		local View = Camera and Camera.ViewportSize or Vector2.new(1280, 720)
		local TargetW = math.clamp(View.X - 24, 300, 540)
		local TargetH = math.clamp(View.Y - 24, 240, 376)
		Window.Size = UDim2.new(0, TargetW, 0, TargetH)
		local X = math.clamp(Window.Position.X.Offset, 12, math.max(12, View.X - TargetW - 12))
		local Y = math.clamp(Window.Position.Y.Offset, 12, math.max(12, View.Y - TargetH - 12))
		Window.Position = UDim2.new(0, X, 0, Y)
	end
	ClampWindow()
	table.insert(Suite.Connections, UserInputService.WindowSizeChanged:Connect(ClampWindow))

	-- Top bar
	local TopBar = Instance.new("Frame")
	TopBar.Name = "TopBar"
	TopBar.Size = UDim2.new(1, 0, 0, 42)
	TopBar.BackgroundColor3 = Palette.Surface
	TopBar.BorderSizePixel = 0
	TopBar.Parent = Window
	Corner(TopBar, 12)

	local TopBarFix = Instance.new("Frame")
	TopBarFix.Size = UDim2.new(1, 0, 0, 12)
	TopBarFix.Position = UDim2.new(0, 0, 1, -12)
	TopBarFix.BackgroundColor3 = Palette.Surface
	TopBarFix.BorderSizePixel = 0
	TopBarFix.Parent = TopBar

	local TitleLabel = Instance.new("TextLabel")
	TitleLabel.Size = UDim2.new(1, -90, 1, 0)
	TitleLabel.Position = UDim2.new(0, 14, 0, 0)
	TitleLabel.BackgroundTransparency = 1
	TitleLabel.TextColor3 = Palette.Text
	TitleLabel.TextSize = 15
	TitleLabel.Font = Enum.Font.GothamBold
	TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	TitleLabel.Text = "Clover Suite"
	TitleLabel.Parent = TopBar

	local VersionLabel = Instance.new("TextLabel")
	VersionLabel.Size = UDim2.new(0, 120, 1, 0)
	VersionLabel.Position = UDim2.new(0, 114, 0, 0)
	VersionLabel.BackgroundTransparency = 1
	VersionLabel.TextColor3 = Palette.Muted
	VersionLabel.TextSize = 11
	VersionLabel.Font = Enum.Font.GothamMedium
	VersionLabel.TextXAlignment = Enum.TextXAlignment.Left
	VersionLabel.Text = Suite.Version
	VersionLabel.Parent = TopBar

	local HideButton = Instance.new("TextButton")
	HideButton.Name = "HideButton"
	HideButton.Size = UDim2.new(0, 28, 0, 28)
	HideButton.Position = UDim2.new(1, -68, 0.5, -14)
	HideButton.BackgroundColor3 = Palette.SurfaceAlt
	HideButton.TextColor3 = Palette.Text
	HideButton.TextSize = 14
	HideButton.Font = Enum.Font.GothamBold
	HideButton.Text = "-"
	HideButton.Parent = TopBar
	Corner(HideButton, 7)

	local CloseButton = Instance.new("TextButton")
	CloseButton.Name = "CloseButton"
	CloseButton.Size = UDim2.new(0, 28, 0, 28)
	CloseButton.Position = UDim2.new(1, -34, 0.5, -14)
	CloseButton.BackgroundColor3 = Palette.SurfaceAlt
	CloseButton.TextColor3 = Palette.Danger
	CloseButton.TextSize = 13
	CloseButton.Font = Enum.Font.GothamBold
	CloseButton.Text = "X"
	CloseButton.Parent = TopBar
	Corner(CloseButton, 7)

	local function SetWindowVisible(Visible)
		Suite.WindowVisible = Visible == true
		Window.Visible = Suite.WindowVisible
		Launcher.Visible = not Suite.WindowVisible
		if Suite.WindowVisible then
			ClampWindow()
		end
	end
	Suite.SetWindowVisible = SetWindowVisible
	Launcher.Visible = not Suite.WindowVisible

	-- Dragging for launcher and window (with click detection for launcher)
	do
		local Dragging = false
		local Moved = false
		local ActiveInput, StartPos, OriginPos
		Launcher.InputBegan:Connect(function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType.Touch then
				Dragging = true
				Moved = false
				ActiveInput = Input
				StartPos = Input.Position
				OriginPos = Launcher.Position
			end
		end)
		UserInputService.InputChanged:Connect(function(Input)
			if Dragging and Input == ActiveInput and (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType.Touch) then
				local Delta = Input.Position - StartPos
				if Delta.Magnitude > 5 then
					Moved = true
				end
				if Moved then
					local Camera = workspace.CurrentCamera
					local View = Camera and Camera.ViewportSize or Vector2.new(1280, 720)
					local MaxX = math.max(0, View.X - Launcher.AbsoluteSize.X)
					local MaxY = math.max(0, View.Y - Launcher.AbsoluteSize.Y)
					local NextX = math.clamp(OriginPos.X.Offset + Delta.X, 0, MaxX)
					local NextY = math.clamp(OriginPos.Y.Offset + Delta.Y, 0, MaxY)
					Launcher.Position = UDim2.new(0, NextX, 0, NextY)
				end
			end
		end)
		UserInputService.InputEnded:Connect(function(Input)
			if Dragging and Input == ActiveInput then
				Dragging = false
				ActiveInput = nil
				if Moved then
					SaveLauncherPos(Launcher.Position)
				else
					SetWindowVisible(true)
				end
			end
		end)
	end
	MakeDraggable(TopBar, Window)

	HideButton.MouseButton1Click:Connect(function()
		SetWindowVisible(false)
	end)
	CloseButton.MouseButton1Click:Connect(function()
		Suite:Destroy()
	end)

	-- Body: Left tab rail + Right page host
	local Body = Instance.new("Frame")
	Body.Name = "Body"
	Body.Size = UDim2.new(1, 0, 1, -42)
	Body.Position = UDim2.new(0, 0, 0, 42)
	Body.BackgroundTransparency = 1
	Body.Parent = Window

	local TabRail = Instance.new("ScrollingFrame")
	TabRail.Name = "TabRail"
	TabRail.Size = UDim2.new(0, 132, 1, 0)
	TabRail.BackgroundColor3 = Palette.Surface
	TabRail.BorderSizePixel = 0
	TabRail.ScrollBarThickness = 3
	TabRail.ScrollBarImageColor3 = Palette.Border
	TabRail.CanvasSize = UDim2.new(0, 0, 0, 0)
	TabRail.AutomaticCanvasSize = Enum.AutomaticSize.Y
	TabRail.Parent = Body
	Padding(TabRail, 8, 6, 8, 6)

	local TabLayout = Instance.new("UIListLayout")
	TabLayout.Padding = UDim.new(0, 4)
	TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	TabLayout.Parent = TabRail

	local Divider = Instance.new("Frame")
	Divider.Size = UDim2.new(0, 1, 1, 0)
	Divider.Position = UDim2.new(0, 132, 0, 0)
	Divider.BackgroundColor3 = Palette.Border
	Divider.BorderSizePixel = 0
	Divider.Parent = Body

	local PageHost = Instance.new("Frame")
	PageHost.Name = "PageHost"
	PageHost.Size = UDim2.new(1, -133, 1, 0)
	PageHost.Position = UDim2.new(0, 133, 0, 0)
	PageHost.BackgroundTransparency = 1
	PageHost.Parent = Body

	-- Notification banner inside window
	local Banner = Instance.new("Frame")
	Banner.Name = "Banner"
	Banner.Size = UDim2.new(1, -16, 0, 0)
	Banner.Position = UDim2.new(0, 8, 1, -8)
	Banner.AnchorPoint = Vector2.new(0, 1)
	Banner.BackgroundColor3 = Palette.SurfaceAlt
	Banner.BorderSizePixel = 0
	Banner.ClipsDescendants = true
	Banner.Visible = false
	Banner.ZIndex = 10
	Banner.Parent = PageHost
	Corner(Banner, 8)
	Stroke(Banner, Palette.Accent, 1.2)

	local BannerAccent = Instance.new("Frame")
	BannerAccent.Size = UDim2.new(0, 4, 1, 0)
	BannerAccent.BackgroundColor3 = Palette.Accent
	BannerAccent.BorderSizePixel = 0
	BannerAccent.ZIndex = 11
	BannerAccent.Parent = Banner

	local BannerText = Instance.new("TextLabel")
	BannerText.Size = UDim2.new(1, -20, 1, -8)
	BannerText.Position = UDim2.new(0, 12, 0, 4)
	BannerText.BackgroundTransparency = 1
	BannerText.TextColor3 = Palette.Text
	BannerText.TextSize = 11
	BannerText.Font = Enum.Font.GothamMedium
	BannerText.TextWrapped = true
	BannerText.TextXAlignment = Enum.TextXAlignment.Left
	BannerText.TextYAlignment = Enum.TextYAlignment.Center
	BannerText.ZIndex = 11
	BannerText.Parent = Banner

	local BannerToken = 0
	function Suite.Notify(Self, Title, Message, Duration, Kind)
		BannerToken += 1
		local Token = BannerToken
		local Color = Palette.Accent
		if Kind == "warn" then
			Color = Palette.Warn
		elseif Kind == "error" then
			Color = Palette.Danger
		elseif Kind == "info" then
			Color = Palette.Muted
		end
		BannerAccent.BackgroundColor3 = Color
		Stroke(Banner, Color, 1.2)
		BannerText.Text = tostring(Title) .. ": " .. tostring(Message)
		local Lines = math.max(1, math.ceil(#tostring(BannerText.Text) / 48))
		local TargetH = math.clamp(Lines * 15 + 12, 32, 74)
		Banner.Visible = true
		TweenService:Create(Banner, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(1, -16, 0, TargetH)}):Play()
		task.delay(Duration or 4, function()
			if not Self.Dead and BannerToken == Token then
				local Out = TweenService:Create(Banner, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Size = UDim2.new(1, -16, 0, 0)})
				Out:Play()
				Out.Completed:Once(function()
					if BannerToken == Token then
						Banner.Visible = false
					end
				end)
			end
		end)
	end

	-- Page and control builders
	local Tabs = {}
	local function CreatePage(Name, Order)
		local TabButton = Instance.new("TextButton")
		TabButton.Name = "Tab_" .. Name
		TabButton.Size = UDim2.new(1, 0, 0, 32)
		TabButton.LayoutOrder = Order
		TabButton.BackgroundColor3 = Palette.Surface
		TabButton.TextColor3 = Palette.Muted
		TabButton.TextSize = 12
		TabButton.Font = Enum.Font.GothamSemibold
		TabButton.TextXAlignment = Enum.TextXAlignment.Left
		TabButton.Text = Name
		TabButton.AutoButtonColor = false
		TabButton.Parent = TabRail
		Corner(TabButton, 7)
		Padding(TabButton, 0, 8, 0, 10)

		local Page = Instance.new("ScrollingFrame")
		Page.Name = "Page_" .. Name
		Page.Size = UDim2.new(1, 0, 1, 0)
		Page.BackgroundTransparency = 1
		Page.BorderSizePixel = 0
		Page.ScrollBarThickness = 4
		Page.ScrollBarImageColor3 = Palette.Border
		Page.CanvasSize = UDim2.new(0, 0, 0, 0)
		Page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		Page.Visible = false
		Page.Parent = PageHost
		Padding(Page, 10, 12, 54, 12)

		local Layout = Instance.new("UIListLayout")
		Layout.Padding = UDim.new(0, 8)
		Layout.SortOrder = Enum.SortOrder.LayoutOrder
		Layout.Parent = Page

		local Entry = {Name = Name, Button = TabButton, Page = Page}
		table.insert(Tabs, Entry)
		TabButton.MouseButton1Click:Connect(function()
			for Index, Item in Tabs do
				local Active = Item == Entry
				Item.Page.Visible = Active
				Item.Button.BackgroundColor3 = Active and Palette.SurfaceAlt or Palette.Surface
				Item.Button.TextColor3 = Active and Palette.Text or Palette.Muted
			end
		end)
		if #Tabs == 1 then
			Page.Visible = true
			TabButton.BackgroundColor3 = Palette.SurfaceAlt
			TabButton.TextColor3 = Palette.Text
		end
		return Page
	end

	local function CreateSection(Page, TitleText, Order)
		local Header = Instance.new("TextLabel")
		Header.Size = UDim2.new(1, 0, 0, 20)
		Header.LayoutOrder = Order or 0
		Header.BackgroundTransparency = 1
		Header.TextColor3 = Palette.Accent
		Header.TextSize = 11
		Header.Font = Enum.Font.GothamBold
		Header.TextXAlignment = Enum.TextXAlignment.Left
		Header.Text = string.upper(tostring(TitleText))
		Header.Parent = Page
		return Header
	end

	local function CreateLabel(Page, InitialText, Order)
		local Label = Instance.new("TextLabel")
		Label.Size = UDim2.new(1, 0, 0, 0)
		Label.AutomaticSize = Enum.AutomaticSize.Y
		Label.LayoutOrder = Order or 0
		Label.BackgroundColor3 = Palette.Surface
		Label.TextColor3 = Palette.Muted
		Label.TextSize = 11
		Label.Font = Enum.Font.GothamMedium
		Label.TextWrapped = true
		Label.TextXAlignment = Enum.TextXAlignment.Left
		Label.Text = tostring(InitialText)
		Label.Parent = Page
		Corner(Label, 7)
		Stroke(Label, Palette.Border, 1)
		Padding(Label, 7, 10, 7, 10)
		return Label
	end

	local function CreateToggle(Page, LabelText, Initial, OnChanged, Order)
		local Row = Instance.new("Frame")
		Row.Size = UDim2.new(1, 0, 0, 34)
		Row.LayoutOrder = Order or 0
		Row.BackgroundColor3 = Palette.Surface
		Row.Parent = Page
		Corner(Row, 7)
		Stroke(Row, Palette.Border, 1)

		local Text = Instance.new("TextLabel")
		Text.Size = UDim2.new(1, -64, 1, 0)
		Text.Position = UDim2.new(0, 10, 0, 0)
		Text.BackgroundTransparency = 1
		Text.TextColor3 = Palette.Text
		Text.TextSize = 12
		Text.Font = Enum.Font.GothamMedium
		Text.TextXAlignment = Enum.TextXAlignment.Left
		Text.TextTruncate = Enum.TextTruncate.AtEnd
		Text.Text = LabelText
		Text.Parent = Row

		local Switch = Instance.new("TextButton")
		Switch.Size = UDim2.new(0, 42, 0, 22)
		Switch.Position = UDim2.new(1, -52, 0.5, -11)
		Switch.Text = ""
		Switch.AutoButtonColor = false
		Switch.Parent = Row
		Corner(Switch, 11)

		local Knob = Instance.new("Frame")
		Knob.Size = UDim2.new(0, 16, 0, 16)
		Knob.Position = UDim2.new(0, 3, 0.5, -8)
		Knob.BackgroundColor3 = Palette.Text
		Knob.BorderSizePixel = 0
		Knob.Parent = Switch
		Corner(Knob, 8)

		local Control = {Value = Initial == true}
		local function ApplyVisual(State, Instant)
			local TargetBg = State and Palette.Accent or Palette.Track
			local TargetPos = State and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
			if Instant then
				Switch.BackgroundColor3 = TargetBg
				Knob.Position = TargetPos
			else
				TweenService:Create(Switch, TweenInfo.new(0.14), {BackgroundColor3 = TargetBg}):Play()
				TweenService:Create(Knob, TweenInfo.new(0.14), {Position = TargetPos}):Play()
			end
		end
		ApplyVisual(Control.Value, true)

		function Control:Set(Value, Silent)
			local Next = Value == true
			local Changed = Next ~= self.Value
			self.Value = Next
			ApplyVisual(Next, Silent)
			if Changed and not Silent and OnChanged then
				OnChanged(Next)
			end
		end
		function Control:Get()
			return self.Value
		end

		Switch.MouseButton1Click:Connect(function()
			Control:Set(not Control.Value, false)
		end)
		return Control
	end

	local function CreateSlider(Page, LabelText, MinValue, MaxValue, Initial, Step, Suffix, OnChanged, Order)
		local StepSize = Step or 1
		local Row = Instance.new("Frame")
		Row.Size = UDim2.new(1, 0, 0, 44)
		Row.LayoutOrder = Order or 0
		Row.BackgroundColor3 = Palette.Surface
		Row.Parent = Page
		Corner(Row, 7)
		Stroke(Row, Palette.Border, 1)

		local Title = Instance.new("TextLabel")
		Title.Size = UDim2.new(1, -86, 0, 18)
		Title.Position = UDim2.new(0, 10, 0, 4)
		Title.BackgroundTransparency = 1
		Title.TextColor3 = Palette.Text
		Title.TextSize = 12
		Title.Font = Enum.Font.GothamMedium
		Title.TextXAlignment = Enum.TextXAlignment.Left
		Title.Text = LabelText
		Title.Parent = Row

		local ValueBox = Instance.new("TextBox")
		ValueBox.Size = UDim2.new(0, 68, 0, 18)
		ValueBox.Position = UDim2.new(1, -78, 0, 4)
		ValueBox.BackgroundColor3 = Palette.SurfaceAlt
		ValueBox.TextColor3 = Palette.Accent
		ValueBox.TextSize = 11
		ValueBox.Font = Enum.Font.GothamBold
		ValueBox.ClearTextOnFocus = false
		ValueBox.Parent = Row
		Corner(ValueBox, 5)

		local Bar = Instance.new("Frame")
		Bar.Size = UDim2.new(1, -20, 0, 6)
		Bar.Position = UDim2.new(0, 10, 0, 30)
		Bar.BackgroundColor3 = Palette.Track
		Bar.BorderSizePixel = 0
		Bar.Parent = Row
		Corner(Bar, 3)

		local Fill = Instance.new("Frame")
		Fill.Size = UDim2.new(0, 0, 1, 0)
		Fill.BackgroundColor3 = Palette.Accent
		Fill.BorderSizePixel = 0
		Fill.Parent = Bar
		Corner(Fill, 3)

		local Thumb = Instance.new("Frame")
		Thumb.Size = UDim2.new(0, 14, 0, 14)
		Thumb.AnchorPoint = Vector2.new(0.5, 0.5)
		Thumb.Position = UDim2.new(0, 0, 0.5, 0)
		Thumb.BackgroundColor3 = Palette.Text
		Thumb.BorderSizePixel = 0
		Thumb.Parent = Bar
		Corner(Thumb, 7)

		local function Round(Val)
			local Snapped = math.floor(Val / StepSize + 0.5) * StepSize
			return math.clamp(math.floor(Snapped * 1000 + 0.5) / 1000, MinValue, MaxValue)
		end

		local Control = {Value = Round(Initial or MinValue)}
		local function FormatVal(Val)
			local S = tostring(Val)
			return Suffix and (S .. Suffix) or S
		end
		local function SyncVisual()
			local Span = math.max(0.0001, MaxValue - MinValue)
			local Alpha = math.clamp((Control.Value - MinValue) / Span, 0, 1)
			Fill.Size = UDim2.new(Alpha, 0, 1, 0)
			Thumb.Position = UDim2.new(Alpha, 0, 0.5, 0)
			ValueBox.Text = FormatVal(Control.Value)
		end
		SyncVisual()

		function Control:Set(Val, Silent)
			if type(Val) ~= "number" or Val ~= Val then
				return
			end
			local Next = Round(Val)
			local Changed = Next ~= self.Value
			self.Value = Next
			SyncVisual()
			if Changed and not Silent and OnChanged then
				OnChanged(Next)
			end
		end
		function Control:Get()
			return self.Value
		end

		ValueBox.FocusLost:Connect(function()
			local Cleaned = string.gsub(ValueBox.Text, "[^%d%.%-]", "")
			local Parsed = tonumber(Cleaned)
			if Parsed then
				Control:Set(Parsed, false)
			else
				SyncVisual()
			end
		end)

		local Sliding = false
		local function UpdateFromX(X)
			local Width = math.max(1, Bar.AbsoluteSize.X)
			local Alpha = math.clamp((X - Bar.AbsolutePosition.X) / Width, 0, 1)
			Control:Set(MinValue + Alpha * (MaxValue - MinValue), false)
		end
		Bar.InputBegan:Connect(function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType.Touch then
				Sliding = true
				UpdateFromX(Input.Position.X)
			end
		end)
		Thumb.InputBegan:Connect(function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType.Touch then
				Sliding = true
			end
		end)
		UserInputService.InputChanged:Connect(function(Input)
			if Sliding and (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType.Touch) then
				UpdateFromX(Input.Position.X)
			end
		end)
		UserInputService.InputEnded:Connect(function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType.Touch then
				Sliding = false
			end
		end)
		return Control
	end

	local function CreateDropdown(Page, LabelText, Options, Initial, OnChanged, Order)
		local Row = Instance.new("Frame")
		Row.Size = UDim2.new(1, 0, 0, 36)
		Row.LayoutOrder = Order or 0
		Row.BackgroundColor3 = Palette.Surface
		Row.Parent = Page
		Corner(Row, 7)
		Stroke(Row, Palette.Border, 1)

		local Label = Instance.new("TextLabel")
		Label.Size = UDim2.new(0.45, -10, 1, 0)
		Label.Position = UDim2.new(0, 10, 0, 0)
		Label.BackgroundTransparency = 1
		Label.TextColor3 = Palette.Text
		Label.TextSize = 12
		Label.Font = Enum.Font.GothamMedium
		Label.TextXAlignment = Enum.TextXAlignment.Left
		Label.TextTruncate = Enum.TextTruncate.AtEnd
		Label.Text = LabelText
		Label.Parent = Row

		local SelectButton = Instance.new("TextButton")
		SelectButton.Size = UDim2.new(0.55, -8, 0, 24)
		SelectButton.Position = UDim2.new(0.45, 0, 0.5, -12)
		SelectButton.BackgroundColor3 = Palette.SurfaceAlt
		SelectButton.TextColor3 = Palette.Text
		SelectButton.TextSize = 11
		SelectButton.Font = Enum.Font.GothamSemibold
		SelectButton.TextTruncate = Enum.TextTruncate.AtEnd
		SelectButton.Parent = Row
		Corner(SelectButton, 6)
		Stroke(SelectButton, Palette.Border, 1)

		local ListFrame = Instance.new("ScrollingFrame")
		ListFrame.Size = UDim2.new(0.55, -8, 0, 128)
		ListFrame.Position = UDim2.new(0.45, 0, 0, 38)
		ListFrame.BackgroundColor3 = Palette.SurfaceAlt
		ListFrame.BorderSizePixel = 0
		ListFrame.ScrollBarThickness = 3
		ListFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
		ListFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
		ListFrame.Visible = false
		ListFrame.ZIndex = 20
		ListFrame.Parent = Page
		Corner(ListFrame, 7)
		Stroke(ListFrame, Palette.Accent, 1)
		Padding(ListFrame, 4, 4, 4, 4)

		local ListLayout = Instance.new("UIListLayout")
		ListLayout.Padding = UDim.new(0, 2)
		ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		ListLayout.Parent = ListFrame

		local CurrentItems = {}
		local Control = {Value = nil}

		local function RebuildButtons()
			for Index, Child in ListFrame:GetChildren() do
				if Child:IsA("TextButton") then
					Child:Destroy()
				end
			end
			for Index, Item in CurrentItems do
				local Id = type(Item) == "table" and Item.Id or Item
				local Text = type(Item) == "table" and Item.Label or tostring(Item)
				local OptBtn = Instance.new("TextButton")
				OptBtn.Size = UDim2.new(1, 0, 0, 24)
				OptBtn.LayoutOrder = Index
				OptBtn.BackgroundColor3 = Id == Control.Value and Palette.AccentSoft or Palette.Surface
				OptBtn.TextColor3 = Id == Control.Value and Palette.Accent or Palette.Text
				OptBtn.TextSize = 11
				OptBtn.Font = Enum.Font.GothamMedium
				OptBtn.TextXAlignment = Enum.TextXAlignment.Left
				OptBtn.TextTruncate = Enum.TextTruncate.AtEnd
				OptBtn.Text = Text
				OptBtn.ZIndex = 21
				OptBtn.Parent = ListFrame
				Corner(OptBtn, 5)
				Padding(OptBtn, 0, 6, 0, 8)
				OptBtn.MouseButton1Click:Connect(function()
					Control:SetCurrent(Id, false)
					ListFrame.Visible = false
				end)
			end
		end

		function Control:SetCurrent(Id, Silent)
			self.Value = Id
			local Display = tostring(Id or "")
			for Index, Item in CurrentItems do
				local ItemId = type(Item) == "table" and Item.Id or Item
				if ItemId == Id then
					Display = type(Item) == "table" and Item.Label or tostring(Item)
					break
				end
			end
			SelectButton.Text = Display ~= "" and Display or "None"
			RebuildButtons()
			if not Silent and OnChanged then
				OnChanged(Id)
			end
		end

		function Control:SetOptions(NewList, KeepId)
			CurrentItems = {}
			for Index, Val in NewList or {} do
				table.insert(CurrentItems, Val)
			end
			local TargetId = KeepId and self.Value or nil
			if not TargetId and #CurrentItems > 0 then
				local First = CurrentItems[1]
				TargetId = type(First) == "table" and First.Id or First
			end
			self.Value = TargetId
			local Display = tostring(TargetId or "")
			for Index, Item in CurrentItems do
				local ItemId = type(Item) == "table" and Item.Id or Item
				if ItemId == TargetId then
					Display = type(Item) == "table" and Item.Label or tostring(Item)
					break
				end
			end
			SelectButton.Text = Display ~= "" and Display or "None"
			RebuildButtons()
		end

		Control:SetOptions(Options or {}, false)
		if Initial ~= nil then
			Control:SetCurrent(Initial, true)
		end

		SelectButton.MouseButton1Click:Connect(function()
			ListFrame.Visible = not ListFrame.Visible
		end)
		return Control
	end

	local function CreateMultiSelect(Page, LabelText, SelectedSet, Order)
		local Container = Instance.new("Frame")
		Container.Size = UDim2.new(1, 0, 0, 152)
		Container.LayoutOrder = Order or 0
		Container.BackgroundColor3 = Palette.Surface
		Container.Parent = Page
		Corner(Container, 7)
		Stroke(Container, Palette.Border, 1)

		local Header = Instance.new("TextLabel")
		Header.Size = UDim2.new(1, -110, 0, 24)
		Header.Position = UDim2.new(0, 10, 0, 4)
		Header.BackgroundTransparency = 1
		Header.TextColor3 = Palette.Text
		Header.TextSize = 12
		Header.Font = Enum.Font.GothamSemibold
		Header.TextXAlignment = Enum.TextXAlignment.Left
		Header.Text = LabelText
		Header.Parent = Container

		local ClearBtn = Instance.new("TextButton")
		ClearBtn.Size = UDim2.new(0, 54, 0, 20)
		ClearBtn.Position = UDim2.new(1, -64, 0, 6)
		ClearBtn.BackgroundColor3 = Palette.SurfaceAlt
		ClearBtn.TextColor3 = Palette.Muted
		ClearBtn.TextSize = 10
		ClearBtn.Font = Enum.Font.GothamSemibold
		ClearBtn.Text = "Clear"
		ClearBtn.Parent = Container
		Corner(ClearBtn, 5)

		local FilterBox = Instance.new("TextBox")
		FilterBox.Size = UDim2.new(1, -20, 0, 22)
		FilterBox.Position = UDim2.new(0, 10, 0, 30)
		FilterBox.BackgroundColor3 = Palette.SurfaceAlt
		FilterBox.TextColor3 = Palette.Text
		FilterBox.PlaceholderColor3 = Palette.Muted
		FilterBox.PlaceholderText = "Filter by name or area..."
		FilterBox.TextSize = 11
		FilterBox.Font = Enum.Font.Gotham
		FilterBox.ClearTextOnFocus = false
		FilterBox.Text = ""
		FilterBox.Parent = Container
		Corner(FilterBox, 5)
		Padding(FilterBox, 0, 6, 0, 6)

		local Scroll = Instance.new("ScrollingFrame")
		Scroll.Size = UDim2.new(1, -16, 1, -60)
		Scroll.Position = UDim2.new(0, 8, 0, 56)
		Scroll.BackgroundTransparency = 1
		Scroll.BorderSizePixel = 0
		Scroll.ScrollBarThickness = 3
		Scroll.ScrollBarImageColor3 = Palette.Border
		Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
		Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		Scroll.Parent = Container

		local ListLayout = Instance.new("UIListLayout")
		ListLayout.Padding = UDim.new(0, 3)
		ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		ListLayout.Parent = Scroll

		local Items = {}
		local Control = {}

		local function RenderRows()
			for Index, Child in Scroll:GetChildren() do
				if Child:IsA("TextButton") then
					Child:Destroy()
				end
			end
			local Query = string.lower(string.match(FilterBox.Text or "", "^%s*(.-)%s*$") or "")
			local Shown = 0
			for Index, Item in Items do
				local Id = type(Item) == "table" and Item.Id or tostring(Item)
				local Label = type(Item) == "table" and Item.Label or Id
				local Group = type(Item) == "table" and Item.Group or ""
				local FullText = Label .. (Group ~= "" and (" (" .. Group .. ")") or "")
				if Query == "" or string.find(string.lower(FullText), Query, 1, true) then
					Shown += 1
					local Checked = SelectedSet[Id] == true
					local RowBtn = Instance.new("TextButton")
					RowBtn.Size = UDim2.new(1, -4, 0, 24)
					RowBtn.LayoutOrder = Shown
					RowBtn.BackgroundColor3 = Checked and Palette.AccentSoft or Palette.SurfaceAlt
					RowBtn.TextColor3 = Checked and Palette.Accent or Palette.Text
					RowBtn.TextSize = 11
					RowBtn.Font = Checked and Enum.Font.GothamBold or Enum.Font.GothamMedium
					RowBtn.TextXAlignment = Enum.TextXAlignment.Left
					RowBtn.TextTruncate = Enum.TextTruncate.AtEnd
					RowBtn.Text = (Checked and "[x] " or "[ ] ") .. FullText
					RowBtn.Parent = Scroll
					Corner(RowBtn, 5)
					Padding(RowBtn, 0, 6, 0, 8)
					RowBtn.MouseButton1Click:Connect(function()
						if SelectedSet[Id] then
							SelectedSet[Id] = nil
						else
							SelectedSet[Id] = true
						end
						RenderRows()
					end)
				end
			end
		end

		function Control:SetItems(NewItems)
			Items = NewItems or {}
			RenderRows()
		end
		function Control:Refresh()
			RenderRows()
		end

		ClearBtn.MouseButton1Click:Connect(function()
			table.clear(SelectedSet)
			RenderRows()
		end)
		FilterBox:GetPropertyChangedSignal("Text"):Connect(RenderRows)
		return Control
	end

	local function CreateButton(Page, ButtonText, OnClick, Order, AccentKind)
		local Btn = Instance.new("TextButton")
		Btn.Size = UDim2.new(1, 0, 0, 30)
		Btn.LayoutOrder = Order or 0
		Btn.BackgroundColor3 = AccentKind == "accent" and Palette.AccentSoft or Palette.SurfaceAlt
		Btn.TextColor3 = AccentKind == "accent" and Palette.Accent or Palette.Text
		Btn.TextSize = 12
		Btn.Font = Enum.Font.GothamSemibold
		Btn.Text = ButtonText
		Btn.Parent = Page
		Corner(Btn, 7)
		Stroke(Btn, AccentKind == "accent" and Palette.Accent or Palette.Border, 1)
		Btn.MouseButton1Click:Connect(function()
			if OnClick then
				OnClick()
			end
		end)
		return Btn
	end

	local function CreateTextBox(Page, LabelText, InitialText, OnChanged, Order)
		local Row = Instance.new("Frame")
		Row.Size = UDim2.new(1, 0, 0, 36)
		Row.LayoutOrder = Order or 0
		Row.BackgroundColor3 = Palette.Surface
		Row.Parent = Page
		Corner(Row, 7)
		Stroke(Row, Palette.Border, 1)

		local Label = Instance.new("TextLabel")
		Label.Size = UDim2.new(0.42, -10, 1, 0)
		Label.Position = UDim2.new(0, 10, 0, 0)
		Label.BackgroundTransparency = 1
		Label.TextColor3 = Palette.Text
		Label.TextSize = 12
		Label.Font = Enum.Font.GothamMedium
		Label.TextXAlignment = Enum.TextXAlignment.Left
		Label.Text = LabelText
		Label.Parent = Row

		local Box = Instance.new("TextBox")
		Box.Size = UDim2.new(0.58, -10, 0, 24)
		Box.Position = UDim2.new(0.42, 0, 0.5, -12)
		Box.BackgroundColor3 = Palette.SurfaceAlt
		Box.TextColor3 = Palette.Text
		Box.TextSize = 11
		Box.Font = Enum.Font.GothamMedium
		Box.ClearTextOnFocus = false
		Box.Text = tostring(InitialText or "")
		Box.Parent = Row
		Corner(Box, 6)
		Stroke(Box, Palette.Border, 1)
		Padding(Box, 0, 6, 0, 6)

		local Control = {Value = Box.Text}
		function Control:Set(Val, Silent)
			local S = tostring(Val or "")
			self.Value = S
			Box.Text = S
			if not Silent and OnChanged then
				OnChanged(S)
			end
		end
		function Control:Get()
			return Box.Text
		end
		Box.FocusLost:Connect(function()
			Control.Value = Box.Text
			if OnChanged then
				OnChanged(Box.Text)
			end
		end)
		return Control
	end

	-- Pages
	local HomePage = CreatePage("Home", 1)
	local FarmPage = CreatePage("Auto Farm", 2)
	local CombatPage = CreatePage("Combat", 3)
	local RaidPage = CreatePage("Raid & Rush", 4)
	local DungeonPage = CreatePage("Dungeon", 5)
	local TravelPage = CreatePage("Travel", 6)
	local ConfigPage = CreatePage("Configs", 7)

	-- 1. Home
	CreateSection(HomePage, "Status & Protection", 1)
	Suite.Controls.Overlay = CreateToggle(HomePage, "Show status overlay", Suite.OverlayEnabled, function(V)
		Suite.OverlayEnabled = V
		Suite:UpdateStatus()
	end, 2)
	Suite.Controls.AntiAfk = CreateToggle(HomePage, "Anti-AFK protection", Suite.Flags.AntiAfk, function(V)
		Suite:Set("AntiAfk", V)
	end, 3)
	Suite.Controls.AfkMethod = CreateDropdown(HomePage, "Anti-AFK input", {"Auto", "Touch", "Mouse"}, Suite.AfkMethod, function(V)
		Suite.AfkMethod = V
	end, 4)
	CreateButton(HomePage, "Test Anti-AFK ping now", function()
		local Ok = Suite:AntiAfkPing()
		Suite:Notify("Anti-AFK", Ok and ("Sent ping #" .. tostring(Suite.AfkPings)) or "Ping failed on this executor", 4, Ok and "success" or "warn")
	end, 5)

	CreateSection(HomePage, "Diagnostics", 6)
	CreateButton(HomePage, "Scan surroundings & dungeon data", function()
		Suite:ScanDungeon()
	end, 7)
	CreateButton(HomePage, "Print visible GUI buttons", function()
		Suite:PrintButtons()
	end, 8)
	CreateButton(HomePage, "List loaded enemies", function()
		Suite:ListLoaded()
	end, 9)

	-- 2. Auto Farm
	CreateSection(FarmPage, "Farming Modes", 1)
	Suite.Switches.Mobs = CreateToggle(FarmPage, "Auto farm selected mobs", false, function(V)
		Suite:Activate("Mobs", V)
	end, 2)
	Suite.Switches.Quest = CreateToggle(FarmPage, "Auto farm selected bosses", false, function(V)
		Suite:Activate("Quest", V)
	end, 3)
	Suite.Switches.Bosses = CreateToggle(FarmPage, "Auto farm world bosses", false, function(V)
		Suite:Activate("Bosses", V)
	end, 4)

	CreateSection(FarmPage, "Targets & Teleport", 5)
	CreateButton(FarmPage, "Refresh mob & boss list", function()
		Suite.NextRefresh = 0
		Suite:RefreshNow()
	end, 6, "accent")
	Suite.Controls.MobList = CreateMultiSelect(FarmPage, "Selected Mobs", Suite.SelectedMobs, 7)
	Suite.Controls.BossList = CreateMultiSelect(FarmPage, "Selected Bosses", Suite.SelectedBosses, 8)
	Suite.Controls.TeleportList = CreateDropdown(FarmPage, "Teleport target", {}, nil, function(Id)
		Suite.TeleportChoice = Id
	end, 9)
	CreateButton(FarmPage, "Teleport to chosen target", function()
		Suite:TeleportTarget(Suite.TeleportChoice)
	end, 10)
	CreateButton(FarmPage, "Teleport to nearest selected mob", function()
		Suite:TeleportNearest(Suite.SelectedMobs, "mobs")
	end, 11)
	CreateButton(FarmPage, "Teleport to nearest selected boss", function()
		Suite:TeleportNearest(Suite.SelectedBosses, "bosses")
	end, 12)

	CreateSection(FarmPage, "Movement & Positioning", 13)
	Suite.Controls.Depth = CreateSlider(FarmPage, "Farm depth below target", 1, 50, Suite.Depth, 0.5, " studs", function(V)
		Suite.Depth = V
	end, 14)
	Suite.Controls.GroundFight = CreateToggle(FarmPage, "Ground-level boss fight", Suite.Flags.GroundFight, function(V)
		Suite:Set("GroundFight", V)
	end, 15)
	Suite.Controls.Broom = CreateToggle(FarmPage, "Use broom while gliding", Suite.Flags.Broom, function(V)
		Suite:Set("Broom", V)
	end, 16)
	Suite.Controls.TravelSpeed = CreateSlider(FarmPage, "Glide speed", 0, 400, Suite.TravelSpeed, 5, " /s", function(V)
		Suite.TravelSpeed = V
	end, 17)
	Suite.Controls.FlyHeight = CreateSlider(FarmPage, "Glide cruise height", 0, 250, Suite.FlyHeight, 5, " studs", function(V)
		Suite.FlyHeight = V
	end, 18)
	Suite.Controls.SwitchDelay = CreateSlider(FarmPage, "Next target delay", 0, 30, Suite.SwitchDelay, 0.5, "s", function(V)
		Suite.SwitchDelay = V
	end, 19)
	Suite.Controls.WatchTimeout = CreateSlider(FarmPage, "Boss no-damage reset", 0, 60, Suite.WatchTimeout, 1, "s", function(V)
		Suite.WatchTimeout = V
	end, 20)

	-- 3. Combat
	CreateSection(CombatPage, "Aura & Aim", 1)
	Suite.Controls.Aura = CreateToggle(CombatPage, "Kill aura (nearby enemies)", Suite.Flags.Aura, function(V)
		Suite:Set("Aura", V)
	end, 2)
	Suite.Controls.AutoAim = CreateToggle(CombatPage, "Auto aim (enemies & players)", Suite.Flags.AutoAim, function(V)
		Suite:Set("AutoAim", V)
	end, 3)
	Suite.Controls.AutoAimRange = CreateSlider(CombatPage, "Auto aim max range", 10, 300, Suite.AutoAimRange, 5, " studs", function(V)
		Suite.AutoAimRange = V
	end, 4)
	Suite.Controls.AttackDelay = CreateSlider(CombatPage, "Extra attack delay", 0, 3, Suite.AttackDelay, 0.05, "s", function(V)
		Suite.AttackDelay = V
	end, 5)

	CreateSection(CombatPage, "Weapon & Skills", 6)
	Suite.Controls.Slot = CreateDropdown(CombatPage, "Weapon slot", {"Auto", "Melee", "Sword", "Grimoire"}, Suite.Slot, function(V)
		Suite.Slot = V
		Suite.NextEquip = 0
	end, 7)
	Suite.Controls.SmartSwitch = CreateToggle(CombatPage, "Smart weapon switching", Suite.Flags.SmartSwitch, function(V)
		Suite:Set("SmartSwitch", V)
	end, 8)
	Suite.Controls.SmartWeapons = CreateDropdown(CombatPage, "Smart weapon pool", {"All", "GrimoireSword", "MeleeGrimoire", "SwordMelee"}, Suite.SmartWeapons, function(V)
		Suite.SmartWeapons = V
		Suite.SmartChoice = nil
	end, 9)
	Suite.Controls.Skills = CreateToggle(CombatPage, "Auto skills (Z X C V G F)", Suite.Flags.Skills, function(V)
		Suite:Set("Skills", V)
	end, 10)
	Suite.Controls.SkillInput = CreateDropdown(CombatPage, "Skill input mode", {"Auto", "Keyboard", "Mobile", "Tap", "Signal"}, Suite.SkillInput, function(V)
		Suite.SkillInput = V
	end, 11)
	Suite.Controls.SkillInterval = CreateSlider(CombatPage, "Skill press interval", 0.05, 1, Suite.SkillInterval, 0.01, "s", function(V)
		Suite.SkillInterval = V
	end, 12)
	Suite.Controls.SkillCooldown = CreateSlider(CombatPage, "Skill cooldown estimate", 1, 30, Suite.SkillCooldown, 1, "s", function(V)
		Suite.SkillCooldown = V
	end, 13)
	Suite.Controls.SpamTime = CreateSlider(CombatPage, "Weapon spam duration", 1, 15, Suite.SpamTime, 0.5, "s", function(V)
		Suite.SpamTime = V
	end, 14)
	CreateButton(CombatPage, "Learn mobile skill buttons (Z X C V G F)", function()
		Suite:StartLearn()
	end, 15)
	CreateButton(CombatPage, "Forget learned skill buttons", function()
		Suite:ForgetSkillButtons()
	end, 16)

	CreateSection(CombatPage, "Union & Potions", 17)
	Suite.Controls.Union = CreateToggle(CombatPage, "Auto Devil Union", Suite.Flags.Union, function(V)
		Suite:Set("Union", V)
	end, 18)
	Suite.Controls.Potion = CreateToggle(CombatPage, "Auto health potion", Suite.Flags.Potion, function(V)
		Suite:Set("Potion", V)
	end, 19)
	Suite.Controls.PotionLow = CreateSlider(CombatPage, "Drink below HP %", 5, 90, Suite.PotionLow, 5, "%", function(V)
		Suite.PotionLow = V
	end, 20)
	Suite.Controls.PotionStop = CreateSlider(CombatPage, "Stop drinking at HP %", 20, 100, Suite.PotionStop, 5, "%", function(V)
		Suite.PotionStop = V
	end, 21)

	-- 4. Raid & Rush
	CreateSection(RaidPage, "Auto Raid", 1)
	Suite.Switches.Raid = CreateToggle(RaidPage, "Auto raid farm", false, function(V)
		Suite:Activate("Raid", V)
	end, 2)
	Suite.Controls.RaidStart = CreateToggle(RaidPage, "Auto start raid", Suite.Flags.RaidStart, function(V)
		Suite:Set("RaidStart", V)
	end, 3)
	Suite.Controls.RaidRepeat = CreateToggle(RaidPage, "Repeat raids automatically", Suite.Flags.RaidRepeat, function(V)
		Suite:Set("RaidRepeat", V)
	end, 4)
	Suite.Controls.RaidName = CreateTextBox(RaidPage, "Raid name", Suite.RaidName, function(V)
		Suite.RaidName = V
	end, 5)
	Suite.Controls.RaidDepth = CreateSlider(RaidPage, "Raid depth below enemy", 0, 20, Suite.RaidDepth, 0.5, " studs", function(V)
		Suite.RaidDepth = V
	end, 6)
	CreateButton(RaidPage, "Save Rhoswen spot here", function()
		Suite:SaveRaidSpot(true)
	end, 7)
	CreateButton(RaidPage, "Save raid circle spot here", function()
		Suite:SaveCircleSpot()
	end, 8)

	CreateSection(RaidPage, "Boss Rush", 9)
	Suite.Switches.BossRush = CreateToggle(RaidPage, "Boss Rush farm", false, function(V)
		Suite:Activate("BossRush", V)
	end, 10)
	Suite.Controls.RushEnter = CreateToggle(RaidPage, "Auto enter & climb Spire", Suite.Flags.RushEnter, function(V)
		Suite:Set("RushEnter", V)
	end, 11)
	Suite.Controls.RushSpend = CreateToggle(RaidPage, "Auto spend crests at cap", Suite.Flags.RushSpend, function(V)
		Suite:Set("RushSpend", V)
	end, 12)
	Suite.Controls.CrestCap = CreateSlider(RaidPage, "Crest spend threshold", 500, 20000, Suite.CrestCap, 250, "", function(V)
		Suite.CrestCap = V
	end, 13)
	CreateButton(RaidPage, "Save Spire door spot here", function()
		Suite:SaveDoorSpot()
	end, 14)
	Suite.Controls.RushList = CreateMultiSelect(RaidPage, "Rush Boss Filter (empty = all)", Suite.SelectedRush, 15)
	Suite.Controls.Shop = CreateToggle(RaidPage, "Auto buy selected shop items", Suite.Flags.Shop, function(V)
		Suite:Set("Shop", V)
	end, 16)
	Suite.Controls.ShopList = CreateMultiSelect(RaidPage, "Trophy Hall Shop Items", Suite.SelectedShop, 17)

	-- 5. Dungeon & Abyss
	CreateSection(DungeonPage, "Starless Well & Abyss", 1)
	Suite.Switches.Dungeon = CreateToggle(DungeonPage, "Auto Starless Well", false, function(V)
		Suite:Activate("Dungeon", V)
	end, 2)
	Suite.Switches.Abyss = CreateToggle(DungeonPage, "Auto Abyss", false, function(V)
		Suite:Activate("Abyss", V)
	end, 3)
	Suite.Controls.Chests = CreateToggle(DungeonPage, "Auto open nearby chests", Suite.Flags.Chests, function(V)
		Suite:Set("Chests", V)
	end, 4)
	Suite.Controls.ChestRange = CreateSlider(DungeonPage, "Chest search radius", 20, 600, Suite.ChestRange, 10, " studs", function(V)
		Suite.ChestRange = V
	end, 5)
	CreateButton(DungeonPage, "Save Starless Well door spot here", function()
		Suite:SaveDgDoor()
	end, 6)
	CreateButton(DungeonPage, "Show screen hints now", function()
		Suite:ShowHints()
	end, 7)

	CreateSection(DungeonPage, "Spy & Debug Logs", 8)
	CreateButton(DungeonPage, "Start remote spy", function()
		Suite:SpyStart()
	end, 9)
	CreateButton(DungeonPage, "Copy spy log", function()
		Suite:SpyCopy()
	end, 10)
	CreateButton(DungeonPage, "Clear spy log", function()
		Suite:SpyClear()
	end, 11)
	Suite.Controls.BossDebug = CreateToggle(DungeonPage, "Boss debug logging", Suite.BossDebug, function(V)
		Suite.BossDebug = V
		if V then
			Suite:DebugStart()
		else
			Suite:DebugStop()
		end
	end, 12)

	-- 6. Travel
	CreateSection(TravelPage, "Kingdom Teleport", 1)
	Suite.Controls.ReloadOnTeleport = CreateToggle(TravelPage, "Auto-reload script on teleport", true, function(V)
		Suite.ReloadOnTeleport = V
	end, 2)
	for Index, Kingdom in Suite.Kingdoms do
		CreateButton(TravelPage, "Travel to " .. Kingdom .. " Kingdom", function()
			Suite:GoKingdom(Kingdom)
		end, 2 + Index)
	end
	CreateButton(TravelPage, "Dump travel & realm data", function()
		Suite:PrintTravelData()
	end, 10)

	-- 7. Configs
	CreateSection(ConfigPage, "Saved Profiles", 1)
	local ConfigNameBox = CreateTextBox(ConfigPage, "Profile name", Suite.ConfigChoice or "Default", function(V)
		Suite.ConfigChoice = V
	end, 2)
	Suite.Controls.ConfigList = CreateDropdown(ConfigPage, "Saved profiles", Suite:ConfigNames(), Suite.ConfigChoice, function(V)
		Suite.ConfigChoice = V
		if V then
			ConfigNameBox:Set(V, true)
		end
	end, 3)

	local function RefreshConfigDropdown(SelectName)
		local Names = Suite:ConfigNames()
		Suite.Controls.ConfigList:SetOptions(Names, false)
		if SelectName then
			Suite.ConfigChoice = SelectName
			Suite.Controls.ConfigList:SetCurrent(SelectName, true)
			ConfigNameBox:Set(SelectName, true)
		end
	end

	CreateButton(ConfigPage, "Save profile", function()
		local Clean = Suite:ConfigName(ConfigNameBox:Get())
		if not Clean then
			Suite:Notify("Config", "Enter a valid profile name first.", 4, "warn")
			return
		end
		local Ok = Suite:ConfigWrite(Clean, Suite:ConfigSnapshot())
		RefreshConfigDropdown(Clean)
		Suite:Notify("Config", Ok and ("Saved profile \"" .. Clean .. "\"") or "Failed to save profile", 5, Ok and "success" or "error")
	end, 4, "accent")
	CreateButton(ConfigPage, "Load profile", function()
		local Clean = Suite:ConfigName(ConfigNameBox:Get()) or Suite.ConfigChoice
		if not Clean then
			Suite:Notify("Config", "Pick or type a profile name first.", 4, "warn")
			return
		end
		local Data = Suite:ConfigRead(Clean)
		if not Data then
			Suite:Notify("Config", "Profile \"" .. Clean .. "\" not found.", 5, "warn")
			return
		end
		local Ok, Err = pcall(Suite.ConfigApply, Suite, Data)
		Suite:Notify("Config", Ok and ("Loaded profile \"" .. Clean .. "\"") or ("Error: " .. tostring(Err)), 5, Ok and "success" or "error")
	end, 5)
	CreateButton(ConfigPage, "Set as default startup profile", function()
		local Clean = Suite:ConfigName(ConfigNameBox:Get()) or Suite.ConfigChoice
		if not Clean then
			Suite:Notify("Config", "Pick or type a profile name first.", 4, "warn")
			return
		end
		Suite:DefaultWrite(Clean)
		Suite:Notify("Config", "Set \"" .. Clean .. "\" as default profile.", 5, "success")
	end, 6)
	CreateButton(ConfigPage, "Delete profile", function()
		local Clean = Suite:ConfigName(ConfigNameBox:Get()) or Suite.ConfigChoice
		if not Clean then
			return
		end
		Suite:ConfigDelete(Clean)
		RefreshConfigDropdown(nil)
		Suite:Notify("Config", "Deleted profile \"" .. Clean .. "\"", 4, "info")
	end, 7)

	Suite.Gui = ScreenGui
	return ScreenGui
end

BuildGui()

table.insert(Suite.Connections, RunService.Heartbeat:Connect(function()
	Suite:Step()
	Suite:UpdateStatus()
end))

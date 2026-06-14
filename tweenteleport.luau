local type = type
local typeof = typeof
local pcall = pcall
local pairs = pairs
local tonumber = tonumber
local tostring = tostring
local stringLower = string.lower
local stringFormat = string.format
local CFrameNew = CFrame.new
local Vector3New = Vector3.new
local TweenInfoNew = TweenInfo.new

local executorCloneref = cloneref
local function cloneref(obj)
	if typeof(obj) ~= "Instance" then
		return obj
	end

	if type(executorCloneref) ~= "function" then
		return obj
	end

	local success, ref = pcall(executorCloneref, obj)
	if success and ref ~= nil then
		return ref
	end

	return obj
end

local TweenService = cloneref(game:GetService("TweenService"))
local Players = cloneref(game:GetService("Players"))

local TweenTeleport = {
	Version = "1.0.0",
	Locations = {},
	Defaults = {
		Duration = 1,
		EasingStyle = Enum.EasingStyle.Linear,
		EasingDirection = Enum.EasingDirection.Out,
		RepeatCount = 0,
		Reverses = false,
		DelayTime = 0
	}
}

local activeTween

local function getOption(options, primary, fallback)
	if type(options) ~= "table" then
		return fallback
	end

	local value = options[primary]
	if value == nil then
		value = options[stringLower(primary)]
	end

	if value == nil then
		return fallback
	end

	return value
end

local function buildTweenInfo(options)
	if typeof(options) == "TweenInfo" then
		return options
	end

	local customTweenInfo = getOption(options, "TweenInfo")
	if typeof(customTweenInfo) == "TweenInfo" then
		return customTweenInfo
	end

	local defaults = TweenTeleport.Defaults
	local duration = tonumber(getOption(options, "Duration", defaults.Duration)) or defaults.Duration
	local repeatCount = tonumber(getOption(options, "RepeatCount", defaults.RepeatCount)) or defaults.RepeatCount
	local delayTime = tonumber(getOption(options, "DelayTime", defaults.DelayTime)) or defaults.DelayTime
	local easingStyle = getOption(options, "EasingStyle", defaults.EasingStyle)
	local easingDirection = getOption(options, "EasingDirection", defaults.EasingDirection)
	local reverses = getOption(options, "Reverses", defaults.Reverses) == true

	if duration < 0 then
		duration = defaults.Duration
	end

	if delayTime < 0 then
		delayTime = defaults.DelayTime
	end

	if typeof(easingStyle) ~= "EnumItem" then
		easingStyle = defaults.EasingStyle
	end

	if typeof(easingDirection) ~= "EnumItem" then
		easingDirection = defaults.EasingDirection
	end

	return TweenInfoNew(duration, easingStyle, easingDirection, repeatCount, reverses, delayTime)
end

local function getLocalCharacter(options)
	local player = getOption(options, "Player", Players.LocalPlayer)
	if not player then
		return nil, "LocalPlayer was not found."
	end

	local character = getOption(options, "Character", player.Character)
	if not character and getOption(options, "WaitForCharacter", true) then
		character = player.CharacterAdded:Wait()
	end

	if not character then
		return nil, "Character was not found."
	end

	return character
end

local function getRootPart(options)
	local customRoot = getOption(options, "RootPart")
	if typeof(customRoot) == "Instance" and customRoot:IsA("BasePart") then
		return customRoot
	end

	local character, characterError = getLocalCharacter(options)
	if not character then
		return nil, characterError
	end

	local rootName = getOption(options, "RootPartName", "HumanoidRootPart")
	local rootPart = character:FindFirstChild(rootName)

	if not rootPart and getOption(options, "WaitForRootPart", true) then
		rootPart = character:WaitForChild(rootName, tonumber(getOption(options, "RootPartTimeout", 5)) or 5)
	end

	if not rootPart then
		rootPart = character.PrimaryPart or character:FindFirstChildWhichIsA("BasePart")
	end

	if not rootPart or not rootPart:IsA("BasePart") then
		return nil, "Root part was not found."
	end

	return rootPart
end

local function instanceToCFrame(instance)
	if instance:IsA("BasePart") then
		return instance.CFrame
	end

	if instance:IsA("Attachment") then
		return instance.WorldCFrame
	end

	if instance:IsA("Model") then
		return instance:GetPivot()
	end

	local rootPart = instance:FindFirstChild("HumanoidRootPart", true)
	if rootPart and rootPart:IsA("BasePart") then
		return rootPart.CFrame
	end

	local basePart = instance:FindFirstChildWhichIsA("BasePart", true)
	if basePart then
		return basePart.CFrame
	end
end

local function applyOffset(cframe, offset)
	local offsetType = typeof(offset)

	if offsetType == "Vector3" then
		return cframe + offset
	end

	if offsetType == "CFrame" then
		return cframe * offset
	end

	if type(offset) == "number" then
		return cframe + Vector3New(0, offset, 0)
	end

	return cframe
end

local function toCFrame(target, options)
	local targetType = typeof(target)
	local cframe

	if targetType == "CFrame" then
		cframe = target
	elseif targetType == "Vector3" then
		cframe = CFrameNew(target)
	elseif targetType == "Instance" then
		cframe = instanceToCFrame(target)
	end

	if not cframe then
		return nil, "Target must be a Vector3, CFrame, BasePart, Model, Attachment, or Instance with a BasePart."
	end

	return applyOffset(cframe, getOption(options, "Offset"))
end

function TweenTeleport.Cancel()
	if not activeTween then
		return false
	end

	activeTween:Cancel()
	activeTween = nil
	return true
end

function TweenTeleport.IsTweening()
	return activeTween ~= nil
end

function TweenTeleport.GetActiveTween()
	return activeTween
end

function TweenTeleport.SetDefaultOptions(options)
	if type(options) ~= "table" then
		return false, "Options must be a table."
	end

	for key, value in pairs(options) do
		if TweenTeleport.Defaults[key] ~= nil then
			TweenTeleport.Defaults[key] = value
		end
	end

	return true
end

function TweenTeleport.SetLocations(locations)
	if type(locations) ~= "table" then
		return false, "Locations must be a table."
	end

	for key in pairs(TweenTeleport.Locations) do
		TweenTeleport.Locations[key] = nil
	end

	for key, value in pairs(locations) do
		TweenTeleport.Locations[key] = value
	end

	return true
end

function TweenTeleport.AddLocation(name, target)
	if name == nil then
		return false, "Location name is required."
	end

	TweenTeleport.Locations[name] = target
	return true
end

function TweenTeleport.RemoveLocation(name)
	TweenTeleport.Locations[name] = nil
	return true
end

function TweenTeleport.GetLocation(name)
	return TweenTeleport.Locations[name]
end

function TweenTeleport.Tween(target, options)
	options = options or {}

	local rootPart, rootError = getRootPart(options)
	if not rootPart then
		return false, rootError
	end

	local targetCFrame, targetError = toCFrame(target, options)
	if not targetCFrame then
		return false, targetError
	end

	TweenTeleport.Cancel()

	local tween = TweenService:Create(rootPart, buildTweenInfo(options), {
		CFrame = targetCFrame
	})

	activeTween = tween

	local finishedConnection
	finishedConnection = tween.Completed:Connect(function()
		if activeTween == tween then
			activeTween = nil
		end

		if finishedConnection then
			finishedConnection:Disconnect()
			finishedConnection = nil
		end
	end)

	tween:Play()

	if getOption(options, "Yield", false) or getOption(options, "Wait", false) then
		tween.Completed:Wait()
	end

	return true, tween
end

function TweenTeleport.ToLocation(name, options)
	local target = TweenTeleport.Locations[name]
	if target == nil then
		return false, stringFormat("Location %q was not found.", tostring(name))
	end

	return TweenTeleport.Tween(target, options)
end

TweenTeleport.Teleport = TweenTeleport.Tween
TweenTeleport.bypass_teleport = TweenTeleport.Tween
TweenTeleport.CloneRef = cloneref

return TweenTeleport

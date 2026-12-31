loadstring(game:HttpGet("https://raw.githubusercontent.com/Nono1983328/Scripts-from-nono/refs/heads/main/Local.lua"))()
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Configuration
local diamondEnabled = false
local stopped = false
local busy = false

local DIAMOND_WAIT = 0.25

-- Detection counters
local diamondDetected = 0
local diamondCollected = 0

local diamondQueue = {}

local seen = setmetatable({}, {__mode = "k"})
local connections = {}

-- Home Part
local home = Instance.new("Part")
home.Name = "TestHomePart"
home.Size = Vector3.new(17.38, 1, 17.49)
home.CFrame = CFrame.new(746.54, -66.108, -342.935)
home.Anchored = true
home.CanCollide = true
home.Transparency = 0.5
home.Parent = Workspace

local function track(connection)
	table.insert(connections, connection)
	return connection
end

-- Remove old GUI
for _, obj in ipairs(playerGui:GetChildren()) do
	if obj.Name == "AtomikHub" then
		obj:Destroy()
	end
end

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "Farm"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 270, 0, 220)
frame.Position = UDim2.new(0, 20, 0, 90)
frame.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 35)
title.BackgroundTransparency = 1
title.Text = "Diamond Farm"
title.TextColor3 = Color3.fromRGB(80, 160, 255)
title.Font = Enum.Font.GothamBlack
title.TextSize = 17
title.Parent = frame

-- Diamond toggle
local diamondToggle = Instance.new("TextButton")
diamondToggle.Size = UDim2.new(0.92, 0, 0, 35)
diamondToggle.Position = UDim2.new(0.04, 0, 0, 42)
diamondToggle.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
diamondToggle.Text = "Teleport to Diamond: OFF"
diamondToggle.TextColor3 = Color3.new(1, 1, 1)
diamondToggle.Font = Enum.Font.GothamSemibold
diamondToggle.TextSize = 13
diamondToggle.Parent = frame

Instance.new("UICorner", diamondToggle).CornerRadius = UDim.new(0, 8)

-- Counter labels
local function createCounter(text, y, color)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -20, 0, 20)
	label.Position = UDim2.new(0, 10, 0, y)
	label.BackgroundTransparency = 1
	label.TextColor3 = color
	label.Font = Enum.Font.GothamBold
	label.TextSize = 13
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = frame

	return label
end

local diamondDetectedLabel = createCounter(
	"Diamonds Detected: 0",
	95,
	Color3.fromRGB(80, 160, 255)
)

local diamondCollectedLabel = createCounter(
	"Diamonds Collected: 0",
	120,
	Color3.fromRGB(50, 200, 255)
)

local function updateUI()
	diamondDetectedLabel.Text =
		"Diamonds Detected: " .. diamondDetected

	diamondCollectedLabel.Text =
		"Diamonds Collected: " .. diamondCollected
end

-- Stop button
local stopButton = Instance.new("TextButton")
stopButton.Name = "StopEverything"
stopButton.Size = UDim2.new(0.92, 0, 0, 32)
stopButton.Position = UDim2.new(0.04, 0, 1, -40)
stopButton.BackgroundColor3 = Color3.fromRGB(150, 30, 30)
stopButton.Text = "STOP EVERYTHING"
stopButton.TextColor3 = Color3.new(1, 1, 1)
stopButton.Font = Enum.Font.GothamBold
stopButton.TextSize = 12
stopButton.Parent = frame

Instance.new("UICorner", stopButton).CornerRadius = UDim.new(0, 8)

-- Show / Hide
local showButton = Instance.new("TextButton")
showButton.Name = "MenuButton"
showButton.Size = UDim2.new(0, 65, 0, 45)
showButton.Position = UDim2.new(0, 12, 0, 12)
showButton.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
showButton.BorderSizePixel = 0
showButton.Text = "Hide"
showButton.TextColor3 = Color3.new(1, 1, 1)
showButton.Font = Enum.Font.GothamSemibold
showButton.TextSize = 14
showButton.Parent = gui

Instance.new("UICorner", showButton).CornerRadius = UDim.new(0, 14)

showButton.MouseButton1Click:Connect(function()
	frame.Visible = not frame.Visible
	showButton.Text = frame.Visible and "Hide" or "Show"
end)

-- Find target part
local function getTargetPart(obj)
	if not obj or not obj:IsDescendantOf(Workspace) then
		return nil
	end

	if obj:IsA("BasePart") then
		return obj
	end

	if obj:IsA("Model") then
		return obj.PrimaryPart
			or obj:FindFirstChildWhichIsA("BasePart", true)
	end

	return nil
end

-- Find named ancestor
local function findNamedAncestor(obj, name)
	local current = obj

	while current and current ~= Workspace do
		if current.Name == name
			and (current:IsA("BasePart") or current:IsA("Model")) then
			return current
		end

		current = current.Parent
	end

	return nil
end

-- Character teleport
local function teleportTo(position)
	local character = player.Character

	if not character then
		warn("Character missing")
		return false
	end

	local root = character:FindFirstChild("HumanoidRootPart")

	if not root then
		warn("HumanoidRootPart missing")
		return false
	end

	character:PivotTo(CFrame.new(position))

	return true
end

-- Return home
local function teleportHome()
	if stopped or not home.Parent then
		return
	end

	if teleportTo(home.Position + Vector3.new(0, 4, 0)) then
		print("1")
	end
end

-- Visit Diamond
local function visitTarget(obj)
	if stopped then return end

	local part = getTargetPart(obj)

	if not part then
		warn("Diamond has no usable part:", obj:GetFullName())
		return
	end

	-- Teleport to Diamond
	local success = teleportTo(
		part.Position + Vector3.new(0, 4, 0)
	)

	if not success then return end

	print("2")

	-- Wait for collection
	task.wait(DIAMOND_WAIT)

	if stopped then return end

	diamondCollected += 1
	updateUI()

	print("3")

	-- Return home
	teleportHome()
end

-- Detect newly spawned Diamonds
local function detectObject(obj)
	if stopped then return end

	local diamond = findNamedAncestor(obj, "Diamond")

	if diamond and not seen[diamond] then
		seen[diamond] = true

		diamondDetected += 1
		table.insert(diamondQueue, diamond)

		print("DIAMOND DETECTED:", diamond:GetFullName())

		updateUI()
	end
end

-- Monitor newly spawned objects
track(Workspace.DescendantAdded:Connect(detectObject))

-- Diamond toggle
diamondToggle.MouseButton1Click:Connect(function()
	if stopped then return end

	diamondEnabled = not diamondEnabled

	diamondToggle.Text = "Teleport to Diamond: "
		.. (diamondEnabled and "ON" or "OFF")

	diamondToggle.BackgroundColor3 = diamondEnabled
		and Color3.fromRGB(25, 95, 160)
		or Color3.fromRGB(32, 32, 32)
end)

-- Clean invalid targets
local function cleanQueue(queue)
	for i = #queue, 1, -1 do
		local obj = queue[i]

		if not obj or not obj:IsDescendantOf(Workspace) then
			table.remove(queue, i)
		end
	end
end

-- Processing loop
task.spawn(function()
	while not stopped do
		if not busy then
			cleanQueue(diamondQueue)

			local target

			if diamondEnabled and #diamondQueue > 0 then
				target = table.remove(diamondQueue, 1)
			end

			if target then
				busy = true

				local success, err = pcall(function()
					visitTarget(target)
				end)

				if not success then
					warn("Teleport error:", err)
				end

				busy = false
			end
		end

		task.wait(0.1)
	end
end)

-- Stop everything
stopButton.MouseButton1Click:Connect(function()
	if stopped then return end

	stopped = true
	diamondEnabled = false

	for _, connection in ipairs(connections) do
		if connection.Connected then
			connection:Disconnect()
		end
	end

	table.clear(diamondQueue)

	if home then
		home:Destroy()
	end

	gui:Destroy()

	print("4")
end)

updateUI()

print("5")

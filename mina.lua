print("hi")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Configuration
local diamondEnabled = false
local soulEnabled = false
local soulCollectionEnabled = false

local stopped = false
local busy = false

local DIAMOND_WAIT = 0.5
local SOUL_WAIT = 0.5

-- Separate Soul Collection settings
local SOUL_COLLECTION_RADIUS = 1500
local SOUL_COLLECTION_RATE = 0.25

-- Detection counters
local diamondDetected = 0
local diamondCollected = 0
local soulDetected = 0
local soulCollected = 0
local autoSoulCount = 0

local diamondQueue = {}
local soulQueue = {}

local seen = setmetatable({}, {__mode = "k"})
local connections = {}

local temporarySoulPart = nil

-- Soul detection settings
local soulWords = {"soul", "alma"}

local blockWords = {
    "shop",
    "robux",
    "gacha",
    "spin",
    "buy",
    "purchase",
    "shopgui",
    "premium"
}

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
    if obj.Name == "Jarvis Hub" or obj.Name == "Jarvis hub" then
        obj:Destroy()
    end
end

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "Jarvis hub"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 270, 0, 345)
frame.Position = UDim2.new(0, 650, 0, 10)
frame.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 35)
title.BackgroundTransparency = 1
title.Text = "Jarvis hub"
title.TextColor3 = Color3.fromRGB(80, 160, 255)
title.Font = Enum.Font.GothamBlack
title.TextSize = 17
title.Parent = frame

-- Button creation
local function createToggle(text, y, color)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0.92, 0, 0, 35)
    button.Position = UDim2.new(0.04, 0, 0, y)
    button.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
    button.Text = text .. ": OFF"
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamSemibold
    button.TextSize = 13
    button.Parent = frame

    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)

    return button, color
end

-- Diamond toggle
local diamondToggle = createToggle(
    "Teleport to Diamond",
    42,
    Color3.fromRGB(25, 95, 160)
)

-- Original Soul teleport toggle
local soulToggle = createToggle(
    "Teleport to Soul",
    83,
    Color3.fromRGB(100, 45, 160)
)

-- Independent Soul Collection toggle
local soulCollectionToggle = createToggle(
    "Soul Collection",
    124,
    Color3.fromRGB(120, 70, 170)
)

-- Counter labels
local function createCounter(text, y, color)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -20, 0, 20)
    label.Position = UDim2.new(0, 10, 0, y)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = color
    label.Font = Enum.Font.GothamBold
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    return label
end

local diamondDetectedLabel = createCounter(
    "Diamonds Detected: 0",
    168,
    Color3.fromRGB(80, 160, 255)
)

local diamondCollectedLabel = createCounter(
    "Diamonds Collected: 0",
    190,
    Color3.fromRGB(50, 200, 255)
)

local soulDetectedLabel = createCounter(
    "Souls Detected: 0",
    218,
    Color3.fromRGB(180, 100, 255)
)

local soulCollectedLabel = createCounter(
    "Souls Collected: 0",
    240,
    Color3.fromRGB(210, 150, 255)
)

local autoSoulLabel = createCounter(
    "Auto Soul Attempts: 0",
    262,
    Color3.fromRGB(190, 130, 255)
)

local function updateUI()
    diamondDetectedLabel.Text =
        "Diamonds Detected: " .. diamondDetected

    diamondCollectedLabel.Text =
        "Diamonds Collected: " .. diamondCollected

    soulDetectedLabel.Text =
        "Souls Detected: " .. soulDetected

    soulCollectedLabel.Text =
        "Souls Collected: " .. soulCollected

    autoSoulLabel.Text =
        "Auto Soul Attempts: " .. autoSoulCount
end

-- Stop button
local stopButton = Instance.new("TextButton")
stopButton.Name = "StopEverything"
stopButton.Size = UDim2.new(0.92, 0, 0, 32)
stopButton.Position = UDim2.new(0.04, 0, 1, -40)
stopButton.BackgroundColor3 = Color3.fromRGB(150, 30, 30)
stopButton.Text = "Stop"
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
        print("Returned Home")
    end
end

-- Create temporary Soul Part
local function createSoulPart(position)
    if temporarySoulPart then
        temporarySoulPart:Destroy()
        temporarySoulPart = nil
    end

    local part = Instance.new("Part")
    part.Name = "TestSoulPart"
    part.Size = Vector3.new(17.38, 1, 17.49)
    part.CFrame = CFrame.new(position - Vector3.new(0, 4, 0))
    part.Anchored = true
    part.CanCollide = true
    part.Transparency = 0.5
    part.Parent = Workspace

    temporarySoulPart = part
    return part
end

-- Remove temporary Soul Part
local function removeSoulPart()
    if temporarySoulPart then
        temporarySoulPart:Destroy()
        temporarySoulPart = nil
    end
end

-- Visit Diamond
local function visitTarget(obj)
    if stopped then
        return
    end

    local part = getTargetPart(obj)

    if not part then
        warn("Diamond has no usable part:", obj:GetFullName())
        return
    end

    local success = teleportTo(
        part.Position + Vector3.new(0, 4, 0)
    )

    if not success then
        return
    end

    print("Diamond reached")

    task.wait(DIAMOND_WAIT)

    if stopped then
        return
    end

    diamondCollected += 1
    updateUI()

    print("Diamond collected")

    teleportHome()
end

-- Soul prompt detection
local function hasWord(text, words)
    for _, word in ipairs(words) do
        if text:find(word, 1, true) then
            return true
        end
    end

    return false
end

local function isSoulPrompt(obj)
    if not obj or not obj:IsA("ProximityPrompt") then
        return false
    end

    if not obj.Enabled then
        return false
    end

    local name = string.lower(
        obj.Name .. " "
        .. tostring(obj.ObjectText) .. " "
        .. tostring(obj.ActionText)
    )

    if hasWord(name, blockWords) then
        return false
    end

    return hasWord(name, soulWords)
end

-- Get Soul position
local function getSoulPosition(prompt)
    local current = prompt.Parent

    while current and current ~= Workspace do
        if current:IsA("BasePart") then
            return current.Position
        end

        if current:IsA("Model") then
            local part = current.PrimaryPart
                or current:FindFirstChildWhichIsA("BasePart", true)

            if part then
                return part.Position
            end
        end

        current = current.Parent
    end

    return nil
end

-- Original Soul system:
-- Teleport only. Do not activate the prompt.
-- Count it after returning home.
local function visitSoul(prompt)
    if stopped then
        return
    end

    if not prompt or not prompt:IsDescendantOf(Workspace) then
        return
    end

    if not isSoulPrompt(prompt) then
        return
    end

    local position = getSoulPosition(prompt)

    if not position then
        warn("Soul has no usable position")
        return
    end

    local targetPosition = position + Vector3.new(0, 4, 0)

    if not teleportTo(targetPosition) then
        return
    end

    createSoulPart(position)

    print("Soul reached (teleport only)")

    task.wait(SOUL_WAIT)

    if stopped then
        removeSoulPart()
        return
    end

    removeSoulPart()

    teleportHome()

    -- Update the original Souls Collected UI after returning home.
    if not stopped then
        soulCollected += 1
        updateUI()
        print("Soul visit completed")
    end
end

-- Detect newly spawned objects
local function detectObject(obj)
    if stopped then
        return
    end

    -- Diamond detection
    local diamond = findNamedAncestor(obj, "Diamond")

    if diamond and not seen[diamond] then
        seen[diamond] = true
        diamondDetected += 1

        table.insert(diamondQueue, diamond)

        print("DIAMOND DETECTED:", diamond:GetFullName())
        updateUI()
    end

    -- Original Soul teleport detection
    if isSoulPrompt(obj) and not seen[obj] then
        seen[obj] = true
        soulDetected += 1

        table.insert(soulQueue, obj)

        print("SOUL DETECTED:", obj:GetFullName())
        updateUI()
    end
end

-- Monitor newly spawned objects
track(Workspace.DescendantAdded:Connect(detectObject))

-- Diamond toggle
diamondToggle.MouseButton1Click:Connect(function()
    if stopped then
        return
    end

    diamondEnabled = not diamondEnabled

    diamondToggle.Text = "Teleport to Diamond: "
        .. (diamondEnabled and "ON" or "OFF")

    diamondToggle.BackgroundColor3 = diamondEnabled
        and Color3.fromRGB(25, 95, 160)
        or Color3.fromRGB(32, 32, 32)
end)

-- Original Soul teleport toggle
soulToggle.MouseButton1Click:Connect(function()
    if stopped then
        return
    end

    soulEnabled = not soulEnabled

    soulToggle.Text = "Teleport to Soul: "
        .. (soulEnabled and "ON" or "OFF")

    soulToggle.BackgroundColor3 = soulEnabled
        and Color3.fromRGB(100, 45, 160)
        or Color3.fromRGB(32, 32, 32)
end)

-- Independent Soul Collection toggle
soulCollectionToggle.MouseButton1Click:Connect(function()
    if stopped then
        return
    end

    soulCollectionEnabled = not soulCollectionEnabled

    soulCollectionToggle.Text = "Soul Collection: "
        .. (soulCollectionEnabled and "ON" or "OFF")

    soulCollectionToggle.BackgroundColor3 = soulCollectionEnabled
        and Color3.fromRGB(120, 70, 170)
        or Color3.fromRGB(32, 32, 32)

    print(
        "[Soul Collection]",
        soulCollectionEnabled and "Enabled" or "Disabled"
    )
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

-- Original Diamond and Soul teleport processing loop
task.spawn(function()
    while not stopped do
        if not busy then
            cleanQueue(diamondQueue)
            cleanQueue(soulQueue)

            local target
            local targetType

            -- Original Soul teleport priority
            if soulEnabled and #soulQueue > 0 then
                target = table.remove(soulQueue, 1)
                targetType = "Soul"

            elseif diamondEnabled and #diamondQueue > 0 then
                target = table.remove(diamondQueue, 1)
                targetType = "Diamond"
            end

            if target then
                busy = true

                local success, err = pcall(function()
                    if targetType == "Diamond" then
                        visitTarget(target)

                    elseif targetType == "Soul" then
                        visitSoul(target)
                    end
                end)

                if not success then
                    warn(targetType .. " error:", err)
                    removeSoulPart()
                end

                busy = false
            end
        end

        task.wait(0.1)
    end
end)

-- Independent Soul Collection system
-- This does not use the original Soul queue or teleport system.
local function doAutoSoulCollection()
    local character = player.Character
    if not character then
        return
    end

    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then
        return
    end

    local myPosition = root.Position

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if stopped or not soulCollectionEnabled then
            break
        end

        if isSoulPrompt(obj) then
            local position = getSoulPosition(obj)

            if position
                and (position - myPosition).Magnitude <= SOUL_COLLECTION_RADIUS then

                pcall(function()
                    if obj.MaxActivationDistance < 1000 then
                        obj.MaxActivationDistance = 1000
                    end

                    fireproximityprompt(obj)
                end)

                autoSoulCount += 1
                updateUI()
            end
        end
    end
end

-- Keep the independent collector running while its toggle is ON.
task.spawn(function()
    while not stopped do
        task.wait(SOUL_COLLECTION_RATE)

        if soulCollectionEnabled and player.Character then
            pcall(doAutoSoulCollection)
        end
    end
end)

-- Stop everything
stopButton.MouseButton1Click:Connect(function()
    if stopped then
        return
    end

    stopped = true

    diamondEnabled = false
    soulEnabled = false
    soulCollectionEnabled = false

    for _, connection in ipairs(connections) do
        if connection.Connected then
            connection:Disconnect()
        end
    end

    table.clear(diamondQueue)
    table.clear(soulQueue)

    removeSoulPart()

    if home then
        home:Destroy()
    end

    gui:Destroy()

    print("Everything stopped")
end)

updateUI()

print("Jarvis Hub Started")

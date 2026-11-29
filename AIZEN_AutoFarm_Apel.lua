-- AI ZEN | AUTO FARM APEL
-- Mobile-friendly draggable UI for Roblox Delta.
-- Catatan: script ini hanya mendukung interaksi berbasis ProximityPrompt.
-- Nama prompt/objek game dapat berbeda; sesuaikan kata kunci di CONFIG bila perlu.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local Player = Players.LocalPlayer

--========================
-- CONFIG
--========================
local TREE_COOLDOWN = 4
local APPLE_SCAN_SECONDS = 18
local MOVE_TIMEOUT = 8
local ARRIVE_DISTANCE = 8
local TREE_WORDS = {"pohon"}
local APPLE_WORDS = {"apel", "apple"}
local PICKUP_WORDS = {"ambil", "collect", "pickup"}

--========================
-- GUI
--========================
pcall(function()
    local old = CoreGui:FindFirstChild("AIZEN_AutoFarmApel")
    if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "AIZEN_AutoFarmApel"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
pcall(function() gui.Parent = CoreGui end)
if not gui.Parent then gui.Parent = Player:WaitForChild("PlayerGui") end

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, 310, 0, 300)
main.Position = UDim2.new(0.5, -155, 0.5, -150)
main.BackgroundColor3 = Color3.fromRGB(13, 10, 25)
main.BorderSizePixel = 0
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(151, 54, 255)
stroke.Thickness = 2
stroke.Parent = main

local header = Instance.new("Frame")
header.Name = "DragHeader"
header.Size = UDim2.new(1, 0, 0, 56)
header.BackgroundColor3 = Color3.fromRGB(28, 15, 52)
header.BorderSizePixel = 0
header.Parent = main
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 14)

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.new(0, 14, 0, 0)
title.Size = UDim2.new(1, -92, 1, 0)
title.Font = Enum.Font.GothamBold
title.Text = "✦  AI ZEN  |  AUTO FARM APEL"
title.TextColor3 = Color3.fromRGB(225, 195, 255)
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.new(0, 34, 0, 32)
minimize.Position = UDim2.new(1, -43, 0, 12)
minimize.BackgroundColor3 = Color3.fromRGB(92, 35, 160)
minimize.Text = "—"
minimize.TextColor3 = Color3.new(1,1,1)
minimize.TextSize = 20
minimize.Font = Enum.Font.GothamBold
minimize.Parent = header
Instance.new("UICorner", minimize).CornerRadius = UDim.new(0, 8)

local status = Instance.new("TextLabel")
status.BackgroundTransparency = 1
status.Position = UDim2.new(0, 16, 0, 66)
status.Size = UDim2.new(1, -32, 0, 28)
status.Font = Enum.Font.GothamBold
status.Text = "STATUS : STOP"
status.TextColor3 = Color3.fromRGB(255, 90, 110)
status.TextSize = 15
status.Parent = main

local info = Instance.new("TextLabel")
info.BackgroundColor3 = Color3.fromRGB(25, 20, 42)
info.Position = UDim2.new(0, 14, 0, 101)
info.Size = UDim2.new(1, -28, 0, 105)
info.Font = Enum.Font.Gotham
info.Text = "• Cari prompt pohon apel\n• Dekati lalu aktifkan pohon\n• Cari dan ambil prompt apel\n• Tunggu 4 detik, ulangi"
info.TextColor3 = Color3.fromRGB(218, 207, 238)
info.TextSize = 12
info.TextXAlignment = Enum.TextXAlignment.Left
info.TextYAlignment = Enum.TextYAlignment.Center
info.Parent = main
Instance.new("UICorner", info).CornerRadius = UDim.new(0, 10)

local function makeButton(text, color, y)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.5, -20, 0, 43)
    b.Position = UDim2.new(y and 0.5 or 0, y and 5 or 14, 0, 220)
    b.BackgroundColor3 = color
    b.Text = text
    b.TextColor3 = Color3.new(1,1,1)
    b.TextSize = 15
    b.Font = Enum.Font.GothamBold
    b.Parent = main
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    return b
end

local startButton = makeButton("▶  START", Color3.fromRGB(123, 39, 220), false)
local stopButton = makeButton("■  STOP", Color3.fromRGB(170, 35, 62), true)

local footer = Instance.new("TextLabel")
footer.BackgroundTransparency = 1
footer.Position = UDim2.new(0, 10, 1, -27)
footer.Size = UDim2.new(1, -20, 0, 18)
footer.Font = Enum.Font.Gotham
footer.Text = "Tahan header untuk menggeser menu"
footer.TextColor3 = Color3.fromRGB(155, 135, 180)
footer.TextSize = 10
footer.Parent = main

-- Drag support: mouse + touch (Android)
local dragging = false
local dragInput, dragStart, startPosition

local function updateDrag(input)
    local delta = input.Position - dragStart
    main.Position = UDim2.new(
        startPosition.X.Scale, startPosition.X.Offset + delta.X,
        startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
    )
end

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.Touch) then
        updateDrag(input)
    end
end)

local minimized = false
minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    for _, child in ipairs(main:GetChildren()) do
        if child ~= header and child ~= stroke and child ~= corner then
            child.Visible = not minimized
        end
    end
    main.Size = minimized and UDim2.new(0, 220, 0, 56) or UDim2.new(0, 310, 0, 300)
    title.Text = minimized and "✦  AI ZEN  |  AUTO FARM" or "✦  AI ZEN  |  AUTO FARM APEL"
    minimize.Text = minimized and "+" or "—"
end)

--========================
-- FARM LOGIC
--========================
local running = false
local function setStatus(text, active)
    status.Text = "STATUS : " .. text
    status.TextColor3 = active and Color3.fromRGB(90, 255, 160) or Color3.fromRGB(255, 90, 110)
end

local function getCharacterParts()
    local char = Player.Character or Player.CharacterAdded:Wait()
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    return char, humanoid, root
end

local function promptText(prompt)
    local parentName = prompt.Parent and prompt.Parent.Name or ""
    return (prompt.Name .. " " .. prompt.ActionText .. " " .. prompt.ObjectText .. " " .. parentName):lower()
end

local function hasWord(text, words)
    for _, word in ipairs(words) do
        if string.find(text, word, 1, true) then return true end
    end
    return false
end

local function getPromptPosition(prompt)
    local p = prompt.Parent
    if not p then return nil end
    if p:IsA("Attachment") then p = p.Parent end
    if p and p:IsA("BasePart") then return p.Position end
    if p and p:IsA("Model") then
        local part = p.PrimaryPart or p:FindFirstChildWhichIsA("BasePart", true)
        if part then return part.Position end
    end
    local ancestor = p and p:FindFirstAncestorOfClass("Model")
    if ancestor then
        local part = ancestor.PrimaryPart or ancestor:FindFirstChildWhichIsA("BasePart", true)
        if part then return part.Position end
    end
    return nil
end

local function getPrompts()
    local found = {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") and obj.Enabled then
            table.insert(found, obj)
        end
    end
    return found
end

local function moveNear(prompt)
    local _, humanoid, root = getCharacterParts()
    local pos = getPromptPosition(prompt)
    if not humanoid or not root or not pos then return false end

    if (root.Position - pos).Magnitude > ARRIVE_DISTANCE then
        humanoid:MoveTo(pos)
        local started = os.clock()
        repeat
            task.wait(0.2)
            if not running then return false end
            _, humanoid, root = getCharacterParts()
            if not humanoid or not root then return false end
        until (root.Position - pos).Magnitude <= ARRIVE_DISTANCE or os.clock() - started >= MOVE_TIMEOUT
    end
    return (root.Position - pos).Magnitude <= math.max(ARRIVE_DISTANCE, 12)
end

local function activate(prompt)
    if not running or not prompt or not prompt.Parent or not prompt.Enabled then return false end
    if not moveNear(prompt) then return false end
    if typeof(fireproximityprompt) == "function" then
        pcall(function() fireproximityprompt(prompt) end)
        task.wait(0.35)
        return true
    end
    return false
end

local function findTreePrompt()
    for _, prompt in ipairs(getPrompts()) do
        local text = promptText(prompt)
        if hasWord(text, TREE_WORDS) then return prompt end
    end
    return nil
end

local function findApplePrompts()
    local list = {}
    for _, prompt in ipairs(getPrompts()) do
        local text = promptText(prompt)
        local isApple = hasWord(text, APPLE_WORDS)
        local isPickup = hasWord(text, PICKUP_WORDS)
        local isTree = hasWord(text, TREE_WORDS)
        if isApple and isPickup and not isTree then
            table.insert(list, prompt)
        end
    end
    return list
end

task.spawn(function()
    while gui.Parent do
        if running then
            setStatus("MENCARI POHON...", true)
            local tree = findTreePrompt()
            if tree then
                setStatus("MENGAKTIFKAN POHON", true)
                activate(tree)
                local scanStart = os.clock()
                local collectedAny = false

                repeat
                    if not running then break end
                    local apples = findApplePrompts()
                    if #apples > 0 then
                        for _, applePrompt in ipairs(apples) do
                            if not running then break end
                            if applePrompt.Parent and applePrompt.Enabled then
                                setStatus("MENGAMBIL APEL", true)
                                if activate(applePrompt) then collectedAny = true end
                            end
                        end
                    end
                    task.wait(0.5)
                until os.clock() - scanStart >= APPLE_SCAN_SECONDS or not running

                if running then
                    setStatus("MENUNGGU 4 DETIK", true)
                    task.wait(TREE_COOLDOWN)
                end
            else
                setStatus("POHON TIDAK DITEMUKAN", false)
                task.wait(2)
            end
        else
            task.wait(0.25)
        end
    end
end)

startButton.MouseButton1Click:Connect(function()
    running = true
    setStatus("AKTIF", true)
end)

stopButton.MouseButton1Click:Connect(function()
    running = false
    setStatus("STOP", false)
end)

setStatus("STOP", false)

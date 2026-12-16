--[[
    Fearless Contract — Menu Base v1
--]]

local CONFIG = {
    MenuKey       = Enum.KeyCode.RightShift,
    MenuVisible   = true,
    AimbotKey     = Enum.KeyCode.E,
    AimbotEnabled = false,
    AimbotFOV     = 120,
    AimbotSmooth  = 0.18,
    AimbotTargetPart = "Head",
    AimbotPrediction  = true,
    AimbotTeamCheck   = true,
    AimbotWallCheck   = false,
    ESPEnabled    = false,
    ESPBox        = true,
    ESPName       = true,
    ESPHealth     = true,
    ESPDistance   = true,
    ESPTracer     = false,
    ESPColor      = Color3.fromRGB(0, 255, 120),
    ESPEnemyColor = Color3.fromRGB(255, 60, 60),
    FOVCircle     = true,
    FOVColor      = Color3.fromRGB(0, 200, 255),
    SpeedEnabled  = false,
    SpeedValue    = 32,
}

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInput  = game:GetService("UserInputService")
local Camera     = workspace.CurrentCamera
local LP         = Players.LocalPlayer

local HAS_DRAWING = (typeof(Drawing) == "table" and Drawing.new ~= nil)

local menuGui = Instance.new("ScreenGui")
menuGui.Name = "FC_Menu"
menuGui.ResetOnSpawn = false
menuGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
menuGui.Parent = (gethui and gethui()) or game:GetService("CoreGui")

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, 460, 0, 420)
main.Position = UDim2.new(0, 40, 0, 40)
main.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = menuGui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 34)
header.BackgroundColor3 = Color3.fromRGB(26, 26, 32)
header.BorderSizePixel = 0
header.Parent = main
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 1, 0)
title.Position = UDim2.new(0, 14, 0, 0)
title.BackgroundTransparency = 1
title.Text = "Fearless Contract"
title.TextColor3 = Color3.fromRGB(235, 235, 235)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 26, 0, 26)
closeBtn.Position = UDim2.new(1, -30, 0, 4)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.Parent = header
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)
closeBtn.MouseButton1Click:Connect(function()
    CONFIG.MenuVisible = false
    main.Visible = false
end)

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -20, 1, -50)
scroll.Position = UDim2.new(0, 10, 0, 42)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.ScrollBarThickness = 4
scroll.Parent = main

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 6)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = scroll

local function makeToggle(label, initial, onChange)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 30)
    btn.BackgroundColor3 = initial and Color3.fromRGB(50, 120, 90) or Color3.fromRGB(32, 32, 40)
    btn.Text = "  " .. label
    btn.TextColor3 = Color3.fromRGB(220, 220, 220)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.AutoButtonColor = false
    btn.Parent = scroll
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local state = initial
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.BackgroundColor3 = state and Color3.fromRGB(50, 120, 90) or Color3.fromRGB(32, 32, 40)
        onChange(state)
    end)
    return btn
end

makeToggle("Aimbot",     CONFIG.AimbotEnabled, function(v) CONFIG.AimbotEnabled = v end)
makeToggle("ESP",        CONFIG.ESPEnabled,    function(v) CONFIG.ESPEnabled    = v end)
makeToggle("FOV Circle", CONFIG.FOVCircle,     function(v) CONFIG.FOVCircle     = v end)
makeToggle("Speed Hack", CONFIG.SpeedEnabled,  function(v) CONFIG.SpeedEnabled  = v end)

local kbBtn = Instance.new("TextButton")
kbBtn.Size = UDim2.new(1, -10, 0, 30)
kbBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 40)
kbBtn.Text = "  Aimbot Key: " .. CONFIG.AimbotKey.Name
kbBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
kbBtn.Font = Enum.Font.Gotham
kbBtn.TextSize = 13
kbBtn.TextXAlignment = Enum.TextXAlignment.Left
kbBtn.Parent = scroll
Instance.new("UICorner", kbBtn).CornerRadius = UDim.new(0, 6)

local bindingMode = false
kbBtn.MouseButton1Click:Connect(function()
    bindingMode = true
    kbBtn.Text = "  Pressione uma tecla..."
end)

UserInput.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == CONFIG.MenuKey then
        CONFIG.MenuVisible = not CONFIG.MenuVisible
        main.Visible = CONFIG.MenuVisible
    end
    if bindingMode and input.UserInputType == Enum.UserInputType.Keyboard then
        CONFIG.AimbotKey = input.KeyCode
        kbBtn.Text = "  Aimbot Key: " .. input.KeyCode.Name
        bindingMode = false
    end
end)

local fovCircle
if HAS_DRAWING then
    fovCircle = Drawing.new("Circle")
    fovCircle.Thickness = 1.5
    fovCircle.NumSides = 60
    fovCircle.Transparency = 1
    fovCircle.Filled = false
end

local espCache = {}

local function createESP()
    if not HAS_DRAWING then return nil end
    local box = Drawing.new("Square")
    box.Thickness = 1
    box.Filled = false
    box.Visible = false

    local name = Drawing.new("Text")
    name.Size = 13
    name.Center = true
    name.Outline = true
    name.Visible = false

    local hp = Drawing.new("Text")
    hp.Size = 12
    hp.Outline = true
    hp.Visible = false

    local dist = Drawing.new("Text")
    dist.Size = 11
    dist.Outline = true
    dist.Visible = false

    local tracer = Drawing.new("Line")
    tracer.Thickness = 1
    tracer.Visible = false

    return { box = box, name = name, hp = hp, dist = dist, tracer = tracer }
end

local function removeESP(player)
    local e = espCache[player]
    if not e then return end
    for _, obj in pairs(e) do
        if obj and obj.Remove then obj:Remove() end
    end
    espCache[player] = nil
end

local function updateESP()
    if not HAS_DRAWING then return end
    local vp = Camera.ViewportSize
    local myChar = LP.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")

    for _, plr in Players:GetPlayers() do
        if plr == LP then continue end
        local e = espCache[plr] or createESP()
        if not e then continue end
        espCache[plr] = e

        local char = plr.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum  = char and char:FindFirstChild("Humanoid")

        if not (CONFIG.ESPEnabled and char and root and hum and hum.Health > 0) then
            for _, obj in pairs(e) do obj.Visible = false end
            continue
        end

        local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
        if not onScreen then
            for _, obj in pairs(e) do obj.Visible = false end
            continue
        end

        local distance = myRoot and (root.Position - myRoot.Position).Magnitude or 0
        local scale = math.clamp(1500 / distance, 20, 320)
        local w, h = scale * 0.55, scale * 1.1

        local color = CONFIG.ESPColor
        if CONFIG.AimbotTeamCheck and plr.Team and LP.Team and plr.Team == LP.Team then
            color = Color3.fromRGB(120, 120, 120)
        end

        e.box.Color = color
        e.box.Size = Vector2.new(w, h)
        e.box.Position = Vector2.new(pos.X - w/2, pos.Y - h/2)
        e.box.Visible = CONFIG.ESPBox

        e.name.Text = plr.Name
        e.name.Position = Vector2.new(pos.X, pos.Y - h/2 - 16)
        e.name.Color = color
        e.name.Visible = CONFIG.ESPName

        e.hp.Text = string.format("%d HP", math.floor(hum.Health))
        e.hp.Position = Vector2.new(pos.X + w/2 + 4, pos.Y - 6)
        e.hp.Color = Color3.fromRGB(255, 255, 255)
        e.hp.Visible = CONFIG.ESPHealth

        e.dist.Text = string.format("%dm", math.floor(distance))
        e.dist.Position = Vector2.new(pos.X, pos.Y + h/2 + 2)
        e.dist.Color = Color3.fromRGB(200, 200, 200)
        e.dist.Visible = CONFIG.ESPDistance

        e.tracer.From = Vector2.new(vp.X/2, 0)
        e.tracer.To = Vector2.new(pos.X, pos.Y)
        e.tracer.Color = color
        e.tracer.Visible = CONFIG.ESPTracer
    end
end

local aimbotActive = false

local function hasLineOfSight(char)
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return false end
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = { LP.Character, Camera }
    params.FilterType = Enum.RaycastFilterType.Exclude
    local dir = (root.Position - Camera.CFrame.Position)
    local result = workspace:Raycast(Camera.CFrame.Position, dir, params)
    return result == nil or result.Instance:IsDescendantOf(char)
end

local function getTarget()
    local best, bestDist = nil, math.huge
    local vpCenter = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    local fov = CONFIG.AimbotFOV / 2

    for _, plr in Players:GetPlayers() do
        if plr == LP then continue end
        if CONFIG.AimbotTeamCheck and plr.Team and LP.Team and plr.Team == LP.Team then continue end

        local char = plr.Character
        local part = char and char:FindFirstChild(CONFIG.AimbotTargetPart)
        local hum  = char and char:FindFirstChild("Humanoid")
        if not (part and hum and hum.Health > 0) then continue end

        local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
        if not onScreen then continue end

        local dist = (Vector2.new(screenPos.X, screenPos.Y) - vpCenter).Magnitude
        if dist > fov then continue end

        if CONFIG.AimbotWallCheck and not hasLineOfSight(char) then continue end
        if dist < bestDist then best, bestDist = part, dist end
    end
    return best
end

local function applyAimbot(dt)
    if not (CONFIG.AimbotEnabled and aimbotActive) then return end
    local target = getTarget()
    if not target then return end

    local targetPos = target.Position
    if CONFIG.AimbotPrediction then
        targetPos = targetPos + target.AssemblyLinearVelocity * dt * 1.5
    end

    local desired = CFrame.new(Camera.CFrame.Position, targetPos)
    Camera.CFrame = Camera.CFrame:Lerp(desired, CONFIG.AimbotSmooth)
end

UserInput.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == CONFIG.AimbotKey then aimbotActive = true end
end)

UserInput.InputEnded:Connect(function(input)
    if input.KeyCode == CONFIG.AimbotKey then aimbotActive = false end
end)

RunService.Heartbeat:Connect(function()
    local char = LP.Character
    local hum = char and char:FindFirstChild("Humanoid")
    if hum and CONFIG.SpeedEnabled then
        hum.WalkSpeed = CONFIG.SpeedValue
    end
end)

RunService.RenderStepped:Connect(function(dt)
    Camera = workspace.CurrentCamera

    if fovCircle then
        fovCircle.Visible = CONFIG.FOVCircle and CONFIG.AimbotEnabled
        fovCircle.Position = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
        fovCircle.Radius = CONFIG.AimbotFOV / 2
        fovCircle.Color = CONFIG.FOVColor
    end

    updateESP()
    applyAimbot(dt)
end)

Players.PlayerRemoving:Connect(removeESP)

print("[FC Menu] Carregado.")

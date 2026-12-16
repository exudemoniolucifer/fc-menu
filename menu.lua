--[[
    Fearless Contract — Menu v2.2 (performance fix)
    Aimbot head-only. Mouse lateral via executor. Loops throttled.
--]]

local CONFIG = {
    MenuKey       = Enum.KeyCode.RightShift,
    MenuVisible   = true,

    AimbotEnabled = false,
    AimbotKey     = Enum.KeyCode.E,
    AimbotBindType = "key", -- "key" | "mouse4" | "mouse5"
    AimbotFOV     = 120,
    AimbotSmooth  = 0.18,
    AimbotPrediction = true,
    AimbotTeamCheck  = true,
    AimbotWallCheck  = false,

    ESPEnabled    = false,
    ESPBox        = true,
    ESPName       = true,
    ESPHealth     = true,
    ESPDistance   = true,
    ESPTracer     = false,
    ESPColor      = Color3.fromRGB(0, 255, 160),
    ESPEnemyColor = Color3.fromRGB(255, 70, 70),

    FOVCircle     = true,
    FOVColor      = Color3.fromRGB(0, 200, 255),

    SpeedEnabled  = false,
    SpeedValue    = 32,
}

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UserInput    = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Camera       = workspace.CurrentCamera
local LP           = Players.LocalPlayer

local HAS_DRAWING = (typeof(Drawing) == "table" and Drawing.new ~= nil)

local function corner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = parent
    return c
end

local function stroke(parent, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(70, 70, 90)
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0.4
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local menuGui = Instance.new("ScreenGui")
menuGui.Name = "FC_Menu"
menuGui.ResetOnSpawn = false
menuGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
menuGui.Parent = (gethui and gethui()) or game:GetService("CoreGui")

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, 520, 0, 440)
main.Position = UDim2.new(0, 40, 0, 40)
main.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = menuGui
corner(main, 12)
stroke(main, Color3.fromRGB(60, 60, 80), 1, 0.3)

local mainGlow = Instance.new("ImageLabel")
mainGlow.Size = UDim2.new(1, 30, 1, 30)
mainGlow.Position = UDim2.new(0, -15, 0, -15)
mainGlow.BackgroundTransparency = 1
mainGlow.Image = "rbxassetid://5028857472"
mainGlow.ImageColor3 = Color3.fromRGB(0, 200, 255)
mainGlow.ImageTransparency = 0.85
mainGlow.ZIndex = 0
mainGlow.Parent = main

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 140, 1, 0)
sidebar.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
sidebar.BorderSizePixel = 0
sidebar.ZIndex = 2
sidebar.Parent = main
corner(sidebar, 12)

local logo = Instance.new("TextLabel")
logo.Size = UDim2.new(1, -16, 0, 44)
logo.Position = UDim2.new(0, 8, 0, 12)
logo.BackgroundTransparency = 1
logo.Text = "FEARLESS"
logo.TextColor3 = Color3.fromRGB(0, 200, 255)
logo.Font = Enum.Font.GothamBlack
logo.TextSize = 16
logo.TextXAlignment = Enum.TextXAlignment.Left
logo.ZIndex = 3
logo.Parent = sidebar

local subLogo = Instance.new("TextLabel")
subLogo.Size = UDim2.new(1, -16, 0, 14)
subLogo.Position = UDim2.new(0, 8, 0, 56)
subLogo.BackgroundTransparency = 1
subLogo.Text = "CONTRACT // CHEAT"
subLogo.TextColor3 = Color3.fromRGB(120, 120, 140)
subLogo.Font = Enum.Font.Gotham
subLogo.TextSize = 9
subLogo.TextXAlignment = Enum.TextXAlignment.Left
subLogo.ZIndex = 3
subLogo.Parent = sidebar

local sideDiv = Instance.new("Frame")
sideDiv.Size = UDim2.new(1, -20, 0, 1)
sideDiv.Position = UDim2.new(0, 10, 0, 82)
sideDiv.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
sideDiv.BorderSizePixel = 0
sideDiv.ZIndex = 3
sideDiv.Parent = sidebar

local statusPill = Instance.new("Frame")
statusPill.Size = UDim2.new(1, -20, 0, 26)
statusPill.Position = UDim2.new(0, 10, 1, -40)
statusPill.BackgroundColor3 = Color3.fromRGB(24, 40, 30)
statusPill.BorderSizePixel = 0
statusPill.ZIndex = 3
statusPill.Parent = sidebar
corner(statusPill, 6)

local statusDot = Instance.new("Frame")
statusDot.Size = UDim2.new(0, 8, 0, 8)
statusDot.Position = UDim2.new(0, 8, 0.5, -4)
statusDot.BackgroundColor3 = Color3.fromRGB(0, 255, 120)
statusDot.BorderSizePixel = 0
statusDot.ZIndex = 4
statusDot.Parent = statusPill
corner(statusDot, 4)

local statusText = Instance.new("TextLabel")
statusText.Size = UDim2.new(1, -24, 1, 0)
statusText.Position = UDim2.new(0, 22, 0, 0)
statusText.BackgroundTransparency = 1
statusText.Text = "LOADED"
statusText.TextColor3 = Color3.fromRGB(0, 220, 130)
statusText.Font = Enum.Font.GothamBold
statusText.TextSize = 10
statusText.TextXAlignment = Enum.TextXAlignment.Left
statusText.ZIndex = 4
statusText.Parent = statusPill

local header = Instance.new("Frame")
header.Size = UDim2.new(1, -140, 0, 44)
header.Position = UDim2.new(0, 140, 0, 0)
header.BackgroundTransparency = 1
header.ZIndex = 3
header.Parent = main

local pageTitle = Instance.new("TextLabel")
pageTitle.Size = UDim2.new(1, -60, 1, 0)
pageTitle.Position = UDim2.new(0, 16, 0, 0)
pageTitle.BackgroundTransparency = 1
pageTitle.Text = "Dashboard"
pageTitle.TextColor3 = Color3.fromRGB(240, 240, 240)
pageTitle.Font = Enum.Font.GothamBold
pageTitle.TextSize = 15
pageTitle.TextXAlignment = Enum.TextXAlignment.Left
pageTitle.ZIndex = 4
pageTitle.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -38, 0.5, -14)
closeBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 52)
closeBtn.Text = "×"
closeBtn.TextColor3 = Color3.fromRGB(200, 200, 210)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 18
closeBtn.AutoButtonColor = false
closeBtn.ZIndex = 4
closeBtn.Parent = header
corner(closeBtn, 6)

closeBtn.MouseEnter:Connect(function()
    closeBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
end)
closeBtn.MouseLeave:Connect(function()
    closeBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 52)
    closeBtn.TextColor3 = Color3.fromRGB(200, 200, 210)
end)
closeBtn.MouseButton1Click:Connect(function()
    CONFIG.MenuVisible = false
    main.Visible = false
end)

local headerDiv = Instance.new("Frame")
headerDiv.Size = UDim2.new(1, -160, 0, 1)
headerDiv.Position = UDim2.new(0, 156, 0, 44)
headerDiv.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
headerDiv.BorderSizePixel = 0
headerDiv.ZIndex = 3
headerDiv.Parent = main

local content = Instance.new("ScrollingFrame")
content.Size = UDim2.new(1, -156, 1, -60)
content.Position = UDim2.new(0, 148, 0, 52)
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.CanvasSize = UDim2.new(0, 0, 0, 0)
content.AutomaticCanvasSize = Enum.AutomaticSize.Y
content.ScrollBarThickness = 3
content.ScrollBarImageColor3 = Color3.fromRGB(0, 200, 255)
content.ZIndex = 3
content.Parent = main

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 8)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = content

local function makeSection(label)
    local s = Instance.new("Frame")
    s.Size = UDim2.new(1, -8, 0, 22)
    s.BackgroundTransparency = 1
    s.Parent = content

    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, 0, 1, 0)
    t.Position = UDim2.new(0, 4, 0, 0)
    t.BackgroundTransparency = 1
    t.Text = string.upper(label)
    t.TextColor3 = Color3.fromRGB(110, 110, 135)
    t.Font = Enum.Font.GothamBold
    t.TextSize = 10
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Parent = s
    return s
end

local function makeToggle(label, initial, onChange)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, -8, 0, 36)
    holder.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
    holder.BorderSizePixel = 0
    holder.Parent = content
    corner(holder, 8)
    local holderStroke = stroke(holder, Color3.fromRGB(45, 45, 62), 1, 0.3)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -70, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = Color3.fromRGB(230, 230, 235)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 2
    lbl.Parent = holder

    local track = Instance.new("Frame")
    track.Size = UDim2.new(0, 38, 0, 18)
    track.Position = UDim2.new(1, -52, 0.5, -9)
    track.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
    track.BorderSizePixel = 0
    track.ZIndex = 2
    track.Parent = holder
    corner(track, 9)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = UDim2.new(0, 2, 0.5, -7)
    knob.BackgroundColor3 = Color3.fromRGB(150, 150, 165)
    knob.BorderSizePixel = 0
    knob.ZIndex = 3
    knob.Parent = track
    corner(knob, 7)

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.ZIndex = 10
    btn.Parent = holder

    local state = initial
    local function refresh()
        local info = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        if state then
            track.BackgroundColor3 = Color3.fromRGB(0, 140, 220)
            knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            TweenService:Create(knob, info, {Position = UDim2.new(1, -16, 0.5, -7)}):Play()
            holderStroke.Color = Color3.fromRGB(0, 180, 255)
            holderStroke.Transparency = 0.2
        else
            track.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
            knob.BackgroundColor3 = Color3.fromRGB(150, 150, 165)
            TweenService:Create(knob, info, {Position = UDim2.new(0, 2, 0.5, -7)}):Play()
            holderStroke.Color = Color3.fromRGB(45, 45, 62)
            holderStroke.Transparency = 0.3
        end
    end

    refresh()

    btn.MouseEnter:Connect(function()
        TweenService:Create(holder, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(30, 30, 40)}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(holder, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(24, 24, 32)}):Play()
    end)

    btn.MouseButton1Click:Connect(function()
        state = not state
        refresh()
        onChange(state)
    end)

    return holder
end

makeSection("Combat")
makeToggle("Aimbot",         CONFIG.AimbotEnabled, function(v) CONFIG.AimbotEnabled = v end)
makeToggle("FOV Circle",     CONFIG.FOVCircle,     function(v) CONFIG.FOVCircle     = v end)

makeSection("Visuals")
makeToggle("ESP",            CONFIG.ESPEnabled,    function(v) CONFIG.ESPEnabled    = v end)
makeToggle("ESP Tracer",     CONFIG.ESPTracer,     function(v) CONFIG.ESPTracer     = v end)
makeToggle("ESP Health",     CONFIG.ESPHealth,     function(v) CONFIG.ESPHealth     = v end)

makeSection("Movement")
makeToggle("Speed Hack",     CONFIG.SpeedEnabled,  function(v) CONFIG.SpeedEnabled  = v end)

local MOUSE_API_NAMES = {
    "ismousebuttonpressed",
    "is_mousebuttonpressed",
    "is_mouse_button_pressed",
    "isMouseButtonPressed",
}

local env = (getfenv and getfenv()) or _G
local mouseAPIs = {}
for _, name in ipairs(MOUSE_API_NAMES) do
    local ok, fn = pcall(function() return env[name] end)
    if ok and type(fn) == "function" then
        table.insert(mouseAPIs, fn)
    end
end

local function isMouseSidePressed(which)
    for _, fn in ipairs(mouseAPIs) do
        local ok, res = pcall(fn, which)
        if ok and res == true then
            return true
        end
    end
    return false
end

makeSection("Binds")

local kbHolder = Instance.new("Frame")
kbHolder.Size = UDim2.new(1, -8, 0, 36)
kbHolder.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
kbHolder.BorderSizePixel = 0
kbHolder.Parent = content
corner(kbHolder, 8)
stroke(kbHolder, Color3.fromRGB(45, 45, 62), 1, 0.3)

local kbLabel = Instance.new("TextLabel")
kbLabel.Size = UDim2.new(1, -110, 1, 0)
kbLabel.Position = UDim2.new(0, 14, 0, 0)
kbLabel.BackgroundTransparency = 1
kbLabel.Text = "Aimbot Bind"
kbLabel.TextColor3 = Color3.fromRGB(230, 230, 235)
kbLabel.Font = Enum.Font.Gotham
kbLabel.TextSize = 13
kbLabel.TextXAlignment = Enum.TextXAlignment.Left
kbLabel.ZIndex = 2
kbLabel.Parent = kbHolder

local kbKey = Instance.new("TextLabel")
kbKey.Size = UDim2.new(0, 76, 0, 22)
kbKey.Position = UDim2.new(1, -88, 0.5, -11)
kbKey.BackgroundColor3 = Color3.fromRGB(0, 140, 220)
kbKey.BorderSizePixel = 0
kbKey.Text = CONFIG.AimbotKey.Name
kbKey.TextColor3 = Color3.fromRGB(255, 255, 255)
kbKey.Font = Enum.Font.GothamBold
kbKey.TextSize = 11
kbKey.ZIndex = 3
kbKey.Parent = kbHolder
corner(kbKey, 5)

local kbBtn = Instance.new("TextButton")
kbBtn.Size = UDim2.new(1, 0, 1, 0)
kbBtn.BackgroundTransparency = 1
kbBtn.Text = ""
kbBtn.AutoButtonColor = false
kbBtn.ZIndex = 10
kbBtn.Parent = kbHolder

local function applyBindVisual()
    if CONFIG.AimbotBindType == "mouse4" then
        kbKey.Text = "Mouse4"
    elseif CONFIG.AimbotBindType == "mouse5" then
        kbKey.Text = "Mouse5"
    else
        kbKey.Text = CONFIG.AimbotKey.Name
    end
    kbKey.BackgroundColor3 = Color3.fromRGB(0, 140, 220)
end

local bindingMode = false
kbBtn.MouseButton1Click:Connect(function()
    bindingMode = true
    kbKey.Text = "..."
    kbKey.BackgroundColor3 = Color3.fromRGB(200, 140, 0)
end)

local function isAimbotBindPressed()
    if CONFIG.AimbotBindType == "mouse4" then
        return isMouseSidePressed(4)
    elseif CONFIG.AimbotBindType == "mouse5" then
        return isMouseSidePressed(5)
    end
    return UserInput:IsKeyDown(CONFIG.AimbotKey)
end

local fovCircle
if HAS_DRAWING then
    fovCircle = Drawing.new("Circle")
    fovCircle.Thickness = 1.5
    fovCircle.NumSides = 64
    fovCircle.Transparency = 1
    fovCircle.Filled = false
end

local espCache = {}

local function createESP()
    if not HAS_DRAWING then return nil end
    local box = Drawing.new("Square")
    box.Thickness = 1.5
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
    tracer.Thickness = 1.5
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

local function hideAllESP()
    for _, e in pairs(espCache) do
        for _, obj in pairs(e) do obj.Visible = false end
    end
end

local lastESP = false

local function updateESP()
    if not CONFIG.ESPEnabled then
        if lastESP then
            hideAllESP()
            lastESP = false
        end
        return
    end
    lastESP = true

    if not HAS_DRAWING then return end

    local vp = Camera.ViewportSize
    local myChar = LP.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local vpCenter = Vector2.new(vp.X/2, vp.Y/2)

    for _, plr in Players:GetPlayers() do
        if plr == LP then continue end

        local char = plr.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum  = char and char:FindFirstChild("Humanoid")

        local e = espCache[plr]
        if not (char and root and hum and hum.Health > 0) then
            if e then
                for _, obj in pairs(e) do obj.Visible = false end
            end
            continue
        end

        if not e then
            e = createESP()
            if not e then continue end
            espCache[plr] = e
        end

        local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
        if not onScreen then
            for _, obj in pairs(e) do obj.Visible = false end
            continue
        end

        local distance = myRoot and (root.Position - myRoot.Position).Magnitude or 0
        local scale = math.clamp(1500 / math.max(distance, 1), 20, 320)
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

        e.tracer.From = Vector2.new(vpCenter.X, 0)
        e.tracer.To = Vector2.new(pos.X, pos.Y)
        e.tracer.Color = color
        e.tracer.Visible = CONFIG.ESPTracer
    end
end

local aimbotActive = false

local function hasLineOfSight(char)
    local head = char:FindFirstChild("Head")
    if not head then return false end
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = { LP.Character, Camera }
    params.FilterType = Enum.RaycastFilterType.Exclude
    local dir = (head.Position - Camera.CFrame.Position)
    local result = workspace:Raycast(Camera.CFrame.Position, dir, params)
    return result == nil or result.Instance:IsDescendantOf(char)
end

local function getHeadTarget()
    local best, bestDist = nil, math.huge
    local vpCenter = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    local fov = CONFIG.AimbotFOV / 2

    for _, plr in Players:GetPlayers() do
        if plr == LP then continue end
        if CONFIG.AimbotTeamCheck and plr.Team and LP.Team and plr.Team == LP.Team then continue end

        local char = plr.Character
        if not char then continue end
        local hum  = char:FindFirstChild("Humanoid")
        local head = char:FindFirstChild("Head")
        if not (hum and hum.Health > 0 and head) then continue end

        local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
        if not onScreen then continue end

        local dist = (Vector2.new(screenPos.X, screenPos.Y) - vpCenter).Magnitude
        if dist > fov then continue end

        if CONFIG.AimbotWallCheck and not hasLineOfSight(char) then continue end
        if dist < bestDist then best, bestDist = head, dist end
    end
    return best
end

local function applyAimbot(dt)
    if not (CONFIG.AimbotEnabled and aimbotActive) then return end
    local head = getHeadTarget()
    if not head then return end

    local targetPos = head.Position
    if CONFIG.AimbotPrediction then
        local vel = head.AssemblyLinearVelocity
        local mag = vel.Magnitude
        if mag > 150 then
            vel = vel.Unit * 150
        end
        targetPos = targetPos + vel * dt * 0.8
    end

    local desired = CFrame.new(Camera.CFrame.Position, targetPos)
    local alpha = math.clamp(1 - math.exp(-CONFIG.AimbotSmooth * 60 * dt), 0, 1)
    Camera.CFrame = Camera.CFrame:Lerp(desired, alpha)
end

UserInput.InputBegan:Connect(function(input, processed)
    if processed then return end

    if bindingMode and input.UserInputType == Enum.UserInputType.Keyboard then
        CONFIG.AimbotBindType = "key"
        CONFIG.AimbotKey = input.KeyCode
        bindingMode = false
        applyBindVisual()
        return
    end

    if input.KeyCode == CONFIG.MenuKey then
        CONFIG.MenuVisible = not CONFIG.MenuVisible
        main.Visible = CONFIG.MenuVisible
    end
end)

local speedAccum = 0
local originalSpeed = 16
local speedWasEnabled = false

RunService.Heartbeat:Connect(function(dt)
    speedAccum += dt
    if speedAccum < 0.1 then return end
    speedAccum = 0

    local char = LP.Character
    local hum = char and char:FindFirstChild("Humanoid")
    if not hum then return end

    if CONFIG.SpeedEnabled then
        if not speedWasEnabled then
            originalSpeed = hum.WalkSpeed
            speedWasEnabled = true
        end
        hum.WalkSpeed = CONFIG.SpeedValue
    elseif speedWasEnabled then
        hum.WalkSpeed = originalSpeed
        speedWasEnabled = false
    end
end)

local espAccum = 0
local ESP_INTERVAL = 1 / 30

RunService.RenderStepped:Connect(function(dt)
    Camera = workspace.CurrentCamera

    if bindingMode then
        if isMouseSidePressed(4) then
            CONFIG.AimbotBindType = "mouse4"
            bindingMode = false
            applyBindVisual()
        elseif isMouseSidePressed(5) then
            CONFIG.AimbotBindType = "mouse5"
            bindingMode = false
            applyBindVisual()
        end
    end

    if CONFIG.AimbotEnabled then
        aimbotActive = isAimbotBindPressed()
    else
        aimbotActive = false
    end

    applyAimbot(dt)

    espAccum += dt
    if espAccum >= ESP_INTERVAL then
        espAccum = 0

        if fovCircle then
            fovCircle.Visible = CONFIG.FOVCircle and CONFIG.AimbotEnabled
            fovCircle.Position = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
            fovCircle.Radius = CONFIG.AimbotFOV / 2
            fovCircle.Color = CONFIG.FOVColor
        end

        updateESP()
    end
end)

Players.PlayerRemoving:Connect(removeESP)

print("[FC Menu] v2.2 carregado. Performance otimizada.")

-- Fearless Contract Hub v2.1 — UI Fluent + binds reduzidos
-- Kanha edition

if game.GameId ~= 10768266283 then
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "Erro",
        Text = "Este script só funciona no Fearless Contract.",
        Duration = 5
    })
    return
end

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace        = game:GetService("Workspace")
local CoreGui          = game:GetService("CoreGui")
local TweenService     = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local Camera      = Workspace.CurrentCamera

-- ==================== SETTINGS ====================
local Settings = {
    ESPEnabled     = true,
    ESPBox         = true,
    ESPName        = true,
    ESPHealth      = true,
    ESPDistance    = true,
    ESPTracers     = true,
    ESPSkeleton    = true,
    ESPColor       = Color3.fromRGB(0, 255, 120),
    ESPTeamColor   = Color3.fromRGB(255, 200, 0),
    ESPMaxDistance = 600,

    AimbotEnabled  = true,
    AimFOV         = 120,
    AimSmoothness  = 0.35,
    AimBone        = "Head",
    AimVisibleOnly = true,
    ShowFOV        = true,
    FOVColor       = Color3.fromRGB(0, 200, 255),

    SilentAimEnabled = false,
    SilentHitChance  = 100,
    SilentFOV        = 200,

    MenuColor   = Color3.fromRGB(28, 30, 38),
    AccentColor = Color3.fromRGB(0, 170, 255),
}

-- ==================== KEYBINDS (só os 3 principais) ====================
local Keybinds = {
    AimHold        = Enum.KeyCode.E,           -- segurar pra puxar
    AimToggle      = Enum.KeyCode.F,           -- liga/desliga aimbot
    ESPToggle      = Enum.KeyCode.H,           -- liga/desliga ESP
    MenuToggle     = Enum.KeyCode.RightShift,  -- esconder/mostrar menu
}

local KeybindLabels = {
    AimHold    = "Aim Hold",
    AimToggle  = "Aim Toggle",
    ESPToggle  = "ESP Toggle",
    MenuToggle = "Menu Toggle",
}

local KeybindsAllowedMouse = {
    Enum.UserInputType.MouseButton1,
    Enum.UserInputType.MouseButton2,
    Enum.UserInputType.MouseButton3,
}

-- ==================== HELPERS ====================
local function getCharacter(p) return p and p.Character end

local function isAlive(p)
    local c = getCharacter(p)
    if not c then return false end
    local h = c:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0
end

local function getDistance(p)
    local c = getCharacter(p)
    if not c or not c:FindFirstChild("HumanoidRootPart") then return math.huge end
    return (c.HumanoidRootPart.Position - Camera.CFrame.Position).Magnitude
end

local function isTeammate(p)
    return p.Team ~= nil and p.Team == LocalPlayer.Team
end

local function worldToScreen(pos)
    local s, on = Camera:WorldToViewportPoint(pos)
    return Vector2.new(s.X, s.Y), on and s.Z > 0
end

-- ==================== ESP ====================
local espObjects = {}

local function createESP(player)
    if player == LocalPlayer then return end
    if espObjects[player] then return end

    local box      = Drawing.new("Square")
    local name     = Drawing.new("Text")
    local health   = Drawing.new("Square")
    local distance = Drawing.new("Text")
    local tracer   = Drawing.new("Line")

    box.Thickness     = 1
    box.Filled        = false
    name.Size         = 14
    name.Center       = true
    name.Outline      = true
    health.Thickness  = 1
    health.Filled     = true
    distance.Size     = 12
    distance.Center   = true
    distance.Outline  = true
    tracer.Thickness  = 1

    local skeleton = {}
    for i = 1, 8 do
        local l = Drawing.new("Line")
        l.Thickness = 1
        skeleton[i] = l
    end

    espObjects[player] = {
        box = box, name = name, health = health,
        distance = distance, tracer = tracer, skeleton = skeleton
    }
end

local function hideESP(objs)
    objs.box.Visible = false
    objs.name.Visible = false
    objs.health.Visible = false
    objs.distance.Visible = false
    objs.tracer.Visible = false
    for _, l in ipairs(objs.skeleton) do l.Visible = false end
end

local function updateESP()
    for player, objs in pairs(espObjects) do
        if not Settings.ESPEnabled or not isAlive(player) then
            hideESP(objs)
            continue
        end

        local char = getCharacter(player)
        local hrp  = char:FindFirstChild("HumanoidRootPart")
        local head = char:FindFirstChild("Head")
        local hum  = char:FindFirstChildOfClass("Humanoid")
        if not (hrp and head and hum) then
            hideESP(objs)
            continue
        end

        local dist = getDistance(player)
        if dist > Settings.ESPMaxDistance then
            hideESP(objs)
            continue
        end

        local rootPos, onScreen = worldToScreen(hrp.Position)
        local headPos           = worldToScreen(head.Position)
        if not onScreen then
            hideESP(objs)
            continue
        end

        local color = isTeammate(player) and Settings.ESPTeamColor or Settings.ESPColor

        local boxHeight = math.abs(headPos.Y - rootPos.Y) * 2.2
        local boxWidth  = boxHeight * 0.6
        objs.box.Size     = Vector2.new(boxWidth, boxHeight)
        objs.box.Position = Vector2.new(rootPos.X - boxWidth / 2, rootPos.Y - boxHeight / 2)
        objs.box.Color    = color
        objs.box.Visible  = Settings.ESPBox

        objs.name.Text     = player.Name
        objs.name.Position = Vector2.new(rootPos.X, rootPos.Y - boxHeight / 2 - 18)
        objs.name.Color    = color
        objs.name.Visible  = Settings.ESPName

        local pct = hum.Health / math.max(hum.MaxHealth, 1)
        objs.health.Size     = Vector2.new(3, boxHeight * pct)
        objs.health.Position = Vector2.new(
            rootPos.X - boxWidth / 2 - 6,
            rootPos.Y + boxHeight / 2 - boxHeight * pct
        )
        objs.health.Color    = Color3.fromRGB(255 * (1 - pct), 255 * pct, 0)
        objs.health.Visible  = Settings.ESPHealth

        objs.distance.Text     = math.floor(dist) .. "m"
        objs.distance.Position = Vector2.new(rootPos.X, rootPos.Y + boxHeight / 2 + 4)
        objs.distance.Color    = color
        objs.distance.Visible  = Settings.ESPDistance

        objs.tracer.From    = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
        objs.tracer.To      = Vector2.new(rootPos.X, rootPos.Y)
        objs.tracer.Color   = color
        objs.tracer.Visible = Settings.ESPTracers

        if Settings.ESPSkeleton then
            local parts = {
                Head      = head,
                Torso     = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"),
                LeftArm   = char:FindFirstChild("LeftUpperArm") or char:FindFirstChild("Left Arm"),
                RightArm  = char:FindFirstChild("RightUpperArm") or char:FindFirstChild("Right Arm"),
                LeftLeg   = char:FindFirstChild("LeftUpperLeg") or char:FindFirstChild("Left Leg"),
                RightLeg  = char:FindFirstChild("RightUpperLeg") or char:FindFirstChild("Right Leg"),
            }
            local conns = {
                {"Head","Torso"}, {"Torso","LeftArm"}, {"Torso","RightArm"},
                {"Torso","LeftLeg"}, {"Torso","RightLeg"},
                {"LeftArm","LeftLeg"}, {"RightArm","RightLeg"},
            }
            local idx = 1
            for _, c in ipairs(conns) do
                local p1, p2 = parts[c[1]], parts[c[2]]
                if p1 and p2 then
                    local s1, o1 = worldToScreen(p1.Position)
                    local s2, o2 = worldToScreen(p2.Position)
                    if o1 and o2 then
                        local line = objs.skeleton[idx]
                        line.From    = s1
                        line.To      = s2
                        line.Color   = color
                        line.Visible = true
                        idx = idx + 1
                    end
                end
            end
            for i = idx, #objs.skeleton do
                objs.skeleton[i].Visible = false
            end
        else
            for _, l in ipairs(objs.skeleton) do l.Visible = false end
        end
    end
end

-- ==================== AIMBOT / SILENT ====================
local fovCircle = Drawing.new("Circle")
fovCircle.Thickness = 1
fovCircle.NumSides  = 60
fovCircle.Filled    = false

local function getClosestTarget(fov)
    local closest, shortest = nil, fov
    local mousePos = UserInputService:GetMouseLocation()

    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if not isAlive(player) then continue end
        if isTeammate(player) then continue end

        local char = getCharacter(player)
        local part = char:FindFirstChild(
            Settings.AimBone == "Head" and "Head" or "HumanoidRootPart"
        )
        if not part then continue end

        local screenPos, onScreen = worldToScreen(part.Position)
        if not onScreen then continue end

        local d = (screenPos - mousePos).Magnitude
        if d < shortest then
            shortest = d
            closest  = player
        end
    end
    return closest
end

local function moveMouse(dx, dy)
    if mousemoverel then
        mousemoverel(dx, dy)
    elseif mousemoveabs then
        local m = UserInputService:GetMouseLocation()
        mousemoveabs(m.X + dx, m.Y + dy)
    end
end

local function aimAt(target, smooth)
    if not target then return end
    local char = getCharacter(target)
    if not char then return end
    local part = char:FindFirstChild(
        Settings.AimBone == "Head" and "Head" or "HumanoidRootPart"
    )
    if not part then return end

    local screenPos, onScreen = worldToScreen(part.Position)
    if not onScreen then return end

    local mousePos = UserInputService:GetMouseLocation()
    local delta = screenPos - mousePos
    moveMouse(delta.X * smooth, delta.Y * smooth)
end

local function silentAimAt(target)
    if not target then return end
    if math.random(1, 100) > Settings.SilentHitChance then return end
    aimAt(target, 1.0)
end

local function isBindPressed(bind)
    if typeof(bind) == "EnumItem" and bind.EnumType == Enum.KeyCode then
        return UserInputService:IsKeyDown(bind)
    elseif typeof(bind) == "EnumItem" and bind.EnumType == Enum.UserInputType then
        return UserInputService:IsMouseButtonPressed(bind)
    end
    return false
end

RunService.RenderStepped:Connect(function()
    fovCircle.Position = UserInputService:GetMouseLocation()
    fovCircle.Radius   = Settings.AimFOV
    fovCircle.Color    = Settings.FOVColor
    fovCircle.Visible  = Settings.ShowFOV and (Settings.AimbotEnabled or Settings.SilentAimEnabled)

    updateESP()

    if Settings.AimbotEnabled and isBindPressed(Keybinds.AimHold) then
        local target = getClosestTarget(Settings.AimFOV)
        if target then aimAt(target, Settings.AimSmoothness) end
    end

    if Settings.SilentAimEnabled then
        local target = getClosestTarget(Settings.SilentFOV)
        if target then silentAimAt(target) end
    end
end)

-- ==================== PLAYER TRACKING ====================
local function hookPlayer(player)
    if player == LocalPlayer then return end
    createESP(player)
    player.CharacterAdded:Connect(function()
        task.wait(0.4)
        createESP(player)
    end)
end

for _, p in ipairs(Players:GetPlayers()) do hookPlayer(p) end
Players.PlayerAdded:Connect(hookPlayer)
Players.PlayerRemoving:Connect(function(p)
    local objs = espObjects[p]
    if objs then
        for _, obj in pairs(objs) do
            if typeof(obj) == "table" then
                for _, l in ipairs(obj) do l:Remove() end
            else
                obj:Remove()
            end
        end
        espObjects[p] = nil
    end
end)

-- ==================== UI HELPERS ====================
local function round(obj, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = obj
end

local function stroke(obj, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(55, 60, 80)
    s.Thickness = thickness or 1
    s.Parent = obj
    return s
end

-- ==================== MENU ====================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FearlessHubV2"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = CoreGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 660, 0, 460)
Main.Position = UDim2.new(0.5, -330, 0.5, -230)
Main.BackgroundColor3 = Settings.MenuColor
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = ScreenGui
round(Main, 10)
stroke(Main, Color3.fromRGB(55, 60, 80), 1)

local MainShadow = Instance.new("ImageLabel")
MainShadow.Size = UDim2.new(1, 40, 1, 40)
MainShadow.Position = UDim2.new(0, -20, 0, -20)
MainShadow.BackgroundTransparency = 1
MainShadow.Image = "rbxassetid://6014261993"
MainShadow.ImageColor3 = Color3.new(0, 0, 0)
MainShadow.ImageTransparency = 0.55
MainShadow.ScaleType = Enum.ScaleType.Slice
MainShadow.SliceCenter = Rect.new(49, 49, 450, 450)
MainShadow.ZIndex = 0
MainShadow.Parent = Main

-- ============ SIDEBAR ============
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 160, 1, 0)
Sidebar.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Main
round(Sidebar, 10)

local Logo = Instance.new("TextLabel")
Logo.Size = UDim2.new(1, 0, 0, 50)
Logo.BackgroundTransparency = 1
Logo.Text = "KANHA HUB"
Logo.TextColor3 = Settings.AccentColor
Logo.Font = Enum.Font.GothamBlack
Logo.TextSize = 18
Logo.Parent = Sidebar

local LogoSub = Instance.new("TextLabel")
LogoSub.Size = UDim2.new(1, 0, 0, 14)
LogoSub.Position = UDim2.new(0, 0, 0, 32)
LogoSub.BackgroundTransparency = 1
LogoSub.Text = "Fearless Contract"
LogoSub.TextColor3 = Color3.fromRGB(120, 130, 160)
LogoSub.Font = Enum.Font.Gotham
LogoSub.TextSize = 10
LogoSub.Parent = Sidebar

local TabList = Instance.new("Frame")
TabList.Size = UDim2.new(1, -16, 1, -70)
TabList.Position = UDim2.new(0, 8, 0, 60)
TabList.BackgroundTransparency = 1
TabList.Parent = Sidebar

local TabLayout = Instance.new("UIListLayout")
TabLayout.Padding = UDim.new(0, 4)
TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
TabLayout.Parent = TabList

-- ============ CONTENT AREA ============
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -160, 1, 0)
Content.Position = UDim2.new(0, 160, 0, 0)
Content.BackgroundTransparency = 1
Content.Parent = Main

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 50)
TopBar.BackgroundTransparency = 1
TopBar.Parent = Content

local PageTitle = Instance.new("TextLabel")
PageTitle.Size = UDim2.new(0, 200, 1, 0)
PageTitle.Position = UDim2.new(0, 24, 0, 0)
PageTitle.BackgroundTransparency = 1
PageTitle.Text = "ESP"
PageTitle.TextColor3 = Color3.fromRGB(240, 245, 255)
PageTitle.Font = Enum.Font.GothamBold
PageTitle.TextSize = 20
PageTitle.TextXAlignment = Enum.TextXAlignment.Left
PageTitle.Parent = TopBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -42, 0, 10)
CloseBtn.BackgroundColor3 = Color3.fromRGB(60, 30, 40)
CloseBtn.Text = "×"
CloseBtn.TextColor3 = Color3.fromRGB(255, 180, 180)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 18
CloseBtn.Parent = TopBar
round(CloseBtn, 6)
CloseBtn.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
end)

local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -24, 1, -60)
Scroll.Position = UDim2.new(0, 12, 0, 54)
Scroll.BackgroundTransparency = 1
Scroll.BorderSizePixel = 0
Scroll.ScrollBarThickness = 3
Scroll.ScrollBarImageColor3 = Settings.AccentColor
Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
Scroll.Parent = Content

local ItemLayout = Instance.new("UIListLayout")
ItemLayout.Padding = UDim.new(0, 8)
ItemLayout.SortOrder = Enum.SortOrder.LayoutOrder
ItemLayout.Parent = Scroll

-- ============ DRAG ============
do
    local dragging, dragStart, startPos
    Main.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = Main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            Main.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

-- ============ TABS ============
local Tabs = {}
local CurrentTab = nil

local function clearContent()
    for _, c in ipairs(Scroll:GetChildren()) do
        if c:IsA("Frame") or c:IsA("TextLabel") or c:IsA("TextButton") then
            c:Destroy()
        end
    end
end

local function makeTabButton(name)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 34)
    btn.BackgroundColor3 = Color3.fromRGB(30, 33, 42)
    btn.BorderSizePixel = 0
    btn.Text = "   " .. name
    btn.TextColor3 = Color3.fromRGB(160, 170, 200)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = TabList
    round(btn, 6)

    local indicator = Instance.new("Frame")
    indicator.Size = UDim2.new(0, 3, 1, 0)
    indicator.BackgroundColor3 = Settings.AccentColor
    indicator.BorderSizePixel = 0
    indicator.Parent = btn
    indicator.Visible = false

    btn.MouseEnter:Connect(function()
        if CurrentTab ~= name then
            TweenService:Create(btn, TweenInfo.new(0.15), {
                BackgroundColor3 = Color3.fromRGB(40, 44, 56)
            }):Play()
        end
    end)
    btn.MouseLeave:Connect(function()
        if CurrentTab ~= name then
            TweenService:Create(btn, TweenInfo.new(0.15), {
                BackgroundColor3 = Color3.fromRGB(30, 33, 42)
            }):Play()
        end
    end)

    return btn, indicator
end

local function selectTab(name)
    if CurrentTab == name then return end
    CurrentTab = name
    PageTitle.Text = name

    for tabName, data in pairs(Tabs) do
        local active = (tabName == name)
        TweenService:Create(data.btn, TweenInfo.new(0.15), {
            BackgroundColor3 = active and Settings.AccentColor or Color3.fromRGB(30, 33, 42),
            TextColor3 = active and Color3.new(1, 1, 1) or Color3.fromRGB(160, 170, 200),
        }):Play()
        data.indicator.Visible = active
    end

    clearContent()
    if name == "ESP" then buildESPTab()
    elseif name == "Aimbot" then buildAimbotTab()
    elseif name == "Silent" then buildSilentTab()
    elseif name == "Colors" then buildColorsTab()
    elseif name == "Keybinds" then buildKeybindsTab()
    end
end

local function createTab(name)
    local btn, indicator = makeTabButton(name)
    Tabs[name] = { btn = btn, indicator = indicator }
    btn.MouseButton1Click:Connect(function() selectTab(name) end)
end

-- ============ WIDGETS ============
local function makeCard(height)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -8, 0, height)
    card.BackgroundColor3 = Color3.fromRGB(34, 37, 46)
    card.BorderSizePixel = 0
    card.Parent = Scroll
    round(card, 8)
    stroke(card, Color3.fromRGB(48, 52, 66), 1)
    return card
end

local function makeToggle(parent, name, getter, setter)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 44)
    row.BackgroundTransparency = 1
    row.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -80, 1, 0)
    label.Position = UDim2.new(0, 12, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(230, 235, 245)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local track = Instance.new("Frame")
    track.Size = UDim2.new(0, 42, 0, 22)
    track.Position = UDim2.new(1, -54, 0.5, -11)
    track.BackgroundColor3 = getter() and Settings.AccentColor or Color3.fromRGB(55, 60, 80)
    track.BorderSizePixel = 0
    track.Parent = row
    round(track, 11)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = UDim2.new(0, getter() and 23 or 3, 0.5, -8)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.BorderSizePixel = 0
    knob.Parent = track
    round(knob, 8)

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = row

    btn.MouseButton1Click:Connect(function()
        local new = not getter()
        setter(new)
        TweenService:Create(track, TweenInfo.new(0.15), {
            BackgroundColor3 = new and Settings.AccentColor or Color3.fromRGB(55, 60, 80)
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.15), {
            Position = UDim2.new(0, new and 23 or 3, 0.5, -8)
        }):Play()
    end)
end

local function makeSlider(parent, name, getter, setter, min, max, step, suffix)
    local card = makeCard(60)
    card.Size = UDim2.new(1, -8, 0, 60)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -20, 0, 20)
    label.Position = UDim2.new(0, 12, 0, 6)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(230, 235, 245)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = card

    local valLabel = Instance.new("TextLabel")
    valLabel.Size = UDim2.new(0, 80, 0, 20)
    valLabel.Position = UDim2.new(1, -92, 0, 6)
    valLabel.BackgroundTransparency = 1
    valLabel.Text = tostring(getter()) .. (suffix or "")
    valLabel.TextColor3 = Settings.AccentColor
    valLabel.Font = Enum.Font.GothamBold
    valLabel.TextSize = 13
    valLabel.TextXAlignment = Enum.TextXAlignment.Right
    valLabel.Parent = card

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -24, 0, 6)
    bar.Position = UDim2.new(0, 12, 0, 40)
    bar.BackgroundColor3 = Color3.fromRGB(50, 54, 68)
    bar.BorderSizePixel = 0
    bar.Parent = card
    round(bar, 3)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((getter() - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Settings.AccentColor
    fill.BorderSizePixel = 0
    fill.Parent = bar
    round(fill, 3)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = UDim2.new((getter() - min) / (max - min), -7, 0.5, -7)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.BorderSizePixel = 0
    knob.Parent = bar
    round(knob, 7)
    stroke(knob, Settings.AccentColor, 2)

    local dragging = false

    local function setFromX(x)
        local absX = bar.AbsolutePosition.X
        local absW = bar.AbsoluteSize.X
        local pct = math.clamp((x - absX) / absW, 0, 1)
        local raw = min + (max - min) * pct
        local snapped = math.floor(raw / step + 0.5) * step
        snapped = math.clamp(snapped, min, max)
        setter(snapped)
        valLabel.Text = tostring(snapped) .. (suffix or "")
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, -7, 0.5, -7)
    end

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = card

    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            setFromX(input.Position.X)
        end
    end)
    btn.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            setFromX(input.Position.X)
        end
    end)

    return card
end

local function makeDropdown(parent, name, options, getter, setter)
    local card = makeCard(44)
    card.Size = UDim2.new(1, -8, 0, 44)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -20, 1, 0)
    label.Position = UDim2.new(0, 12, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(230, 235, 245)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = card

    local current = Instance.new("TextLabel")
    current.Size = UDim2.new(0, 100, 1, 0)
    current.Position = UDim2.new(1, -112, 0, 0)
    current.BackgroundTransparency = 1
    current.Text = tostring(getter()) .. " ▾"
    current.TextColor3 = Settings.AccentColor
    current.Font = Enum.Font.GothamBold
    current.TextSize = 13
    current.TextXAlignment = Enum.TextXAlignment.Right
    current.Parent = card

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = card

    local open = false
    local list = nil

    btn.MouseButton1Click:Connect(function()
        if open then
            if list then list:Destroy() end
            open = false
            return
        end
        open = true
        list = Instance.new("Frame")
        list.Size = UDim2.new(1, 0, 0, #options * 30)
        list.Position = UDim2.new(0, 0, 1, 4)
        list.BackgroundColor3 = Color3.fromRGB(40, 44, 56)
        list.BorderSizePixel = 0
        list.Parent = card
        list.ZIndex = 5
        round(list, 6)
        stroke(list, Color3.fromRGB(60, 65, 90), 1)

        for i, opt in ipairs(options) do
            local optBtn = Instance.new("TextButton")
            optBtn.Size = UDim2.new(1, 0, 0, 30)
            optBtn.Position = UDim2.new(0, 0, 0, (i - 1) * 30)
            optBtn.BackgroundTransparency = 1
            optBtn.Text = "  " .. opt
            optBtn.TextColor3 = Color3.fromRGB(220, 230, 250)
            optBtn.Font = Enum.Font.Gotham
            optBtn.TextSize = 13
            optBtn.TextXAlignment = Enum.TextXAlignment.Left
            optBtn.ZIndex = 6
            optBtn.Parent = list
            optBtn.MouseButton1Click:Connect(function()
                setter(opt)
                current.Text = opt .. " ▾"
                if list then list:Destroy() end
                open = false
            end)
        end
    end)
end

local function makeColorPicker(parent, name, getter, setter)
    local card = makeCard(44)
    card.Size = UDim2.new(1, -8, 0, 44)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -80, 1, 0)
    label.Position = UDim2.new(0, 12, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(230, 235, 245)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = card

    local swatch = Instance.new("Frame")
    swatch.Size = UDim2.new(0, 44, 0, 24)
    swatch.Position = UDim2.new(1, -56, 0.5, -12)
    swatch.BackgroundColor3 = getter()
    swatch.BorderSizePixel = 0
    swatch.Parent = card
    round(swatch, 6)
    stroke(swatch, Color3.fromRGB(80, 85, 110), 1)

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = card

    local panel = nil
    local open = false

    btn.MouseButton1Click:Connect(function()
        if open then
            if panel then panel:Destroy() end
            open = false
            return
        end
        open = true
        panel = Instance.new("Frame")
        panel.Size = UDim2.new(0, 220, 0, 140)
        panel.Position = UDim2.new(1, -220, 1, 4)
        panel.BackgroundColor3 = Color3.fromRGB(40, 44, 56)
        panel.BorderSizePixel = 0
        panel.Parent = card
        panel.ZIndex = 10
        round(panel, 8)
        stroke(panel, Color3.fromRGB(60, 65, 90), 1)

        local function sliderRow(labelText, y, curVal, setV)
            local l = Instance.new("TextLabel")
            l.Size = UDim2.new(0, 50, 0, 24)
            l.Position = UDim2.new(0, 10, 0, y)
            l.BackgroundTransparency = 1
            l.Text = labelText
            l.TextColor3 = Color3.fromRGB(200, 210, 230)
            l.Font = Enum.Font.Gotham
            l.TextSize = 12
            l.TextXAlignment = Enum.TextXAlignment.Left
            l.Parent = panel
            l.ZIndex = 11

            local bar = Instance.new("Frame")
            bar.Size = UDim2.new(1, -80, 0, 6)
            bar.Position = UDim2.new(0, 60, 0, y + 9)
            bar.BackgroundColor3 = Color3.fromRGB(60, 65, 90)
            bar.BorderSizePixel = 0
            bar.Parent = panel
            bar.ZIndex = 11
            round(bar, 3)

            local fill = Instance.new("Frame")
            fill.Size = UDim2.new(curVal / 255, 0, 1, 0)
            fill.BackgroundColor3 = Settings.AccentColor
            fill.BorderSizePixel = 0
            fill.Parent = bar
            fill.ZIndex = 12
            round(fill, 3)

            local btn2 = Instance.new("TextButton")
            btn2.Size = UDim2.new(1, 0, 1, 0)
            btn2.BackgroundTransparency = 1
            btn2.Text = ""
            btn2.ZIndex = 13
            btn2.Parent = bar

            local dragging = false
            local function setFromX(x)
                local absX = bar.AbsolutePosition.X
                local absW = bar.AbsoluteSize.X
                local pct = math.clamp((x - absX) / absW, 0, 1)
                local v = math.floor(pct * 255)
                setV(v)
                fill.Size = UDim2.new(pct, 0, 1, 0)
            end
            btn2.InputBegan:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                    dragging = true
                    setFromX(inp.Position.X)
                end
            end)
            btn2.InputEnded:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                    dragging = false
                end
            end)
            UserInputService.InputChanged:Connect(function(inp)
                if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
                    setFromX(inp.Position.X)
                end
            end)
        end

        local r, g, b = getter().R * 255, getter().G * 255, getter().B * 255

        sliderRow("R", 10, r, function(v)
            r = v
            setter(Color3.fromRGB(r, g, b))
            swatch.BackgroundColor3 = Color3.fromRGB(r, g, b)
        end)
        sliderRow("G", 45, g, function(v)
            g = v
            setter(Color3.fromRGB(r, g, b))
            swatch.BackgroundColor3 = Color3.fromRGB(r, g, b)
        end)
        sliderRow("B", 80, b, function(v)
            b = v
            setter(Color3.fromRGB(r, g, b))
            swatch.BackgroundColor3 = Color3.fromRGB(r, g, b)
        end)
    end)
end

-- ============ TABS BUILDERS ============
function buildESPTab()
    local card = makeCard(0)
    card.Size = UDim2.new(1, -8, 0, 44 * 7 + 16)
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 2)
    layout.Parent = card

    makeToggle(card, "ESP Master", function() return Settings.ESPEnabled end, function(v) Settings.ESPEnabled = v end)
    makeToggle(card, "Box",        function() return Settings.ESPBox end,     function(v) Settings.ESPBox = v end)
    makeToggle(card, "Name",       function() return Settings.ESPName end,    function(v) Settings.ESPName = v end)
    makeToggle(card, "Health",     function() return Settings.ESPHealth end,  function(v) Settings.ESPHealth = v end)
    makeToggle(card, "Distance",   function() return Settings.ESPDistance end,function(v) Settings.ESPDistance = v end)
    makeToggle(card, "Tracers",    function() return Settings.ESPTracers end, function(v) Settings.ESPTracers = v end)
    makeToggle(card, "Skeleton",   function() return Settings.ESPSkeleton end,function(v) Settings.ESPSkeleton = v end)

    makeSlider(Scroll, "Max Distance", function() return Settings.ESPMaxDistance end, function(v) Settings.ESPMaxDistance = v end, 100, 3000, 50, "m")
end

function buildAimbotTab()
    local card = makeCard(0)
    card.Size = UDim2.new(1, -8, 0, 44 * 3 + 16)
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 2)
    layout.Parent = card

    makeToggle(card, "Aimbot",       function() return Settings.AimbotEnabled end,  function(v) Settings.AimbotEnabled = v end)
    makeToggle(card, "Visible Only", function() return Settings.AimVisibleOnly end, function(v) Settings.AimVisibleOnly = v end)
    makeToggle(card, "Show FOV",     function() return Settings.ShowFOV end,        function(v) Settings.ShowFOV = v end)

    makeSlider(Scroll, "FOV",    function() return Settings.AimFOV end,        function(v) Settings.AimFOV = v end,        10, 600, 5, "px")
    makeSlider(Scroll, "Power",  function() return Settings.AimSmoothness end, function(v) Settings.AimSmoothness = v end, 0.05, 1.0, 0.05, "")
    makeDropdown(Scroll, "Target Bone", { "Head", "Torso" }, function() return Settings.AimBone end, function(v) Settings.AimBone = v end)
end

function buildSilentTab()
    local card = makeCard(0)
    card.Size = UDim2.new(1, -8, 0, 44 * 1 + 16)
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 2)
    layout.Parent = card

    makeToggle(card, "Silent Aim", function() return Settings.SilentAimEnabled end, function(v) Settings.SilentAimEnabled = v end)

    makeSlider(Scroll, "Silent FOV", function() return Settings.SilentFOV end,       function(v) Settings.SilentFOV = v end,       10, 600, 5, "px")
    makeSlider(Scroll, "Hit Chance", function() return Settings.SilentHitChance end, function(v) Settings.SilentHitChance = v end, 0, 100, 5, "%")
end

function buildColorsTab()
    makeColorPicker(Scroll, "ESP Visible", function() return Settings.ESPColor end, function(v) Settings.ESPColor = v end)
    makeColorPicker(Scroll, "ESP Team",    function() return Settings.ESPTeamColor end, function(v) Settings.ESPTeamColor = v end)
    makeColorPicker(Scroll, "FOV Circle",  function() return Settings.FOVColor end, function(v) Settings.FOVColor = v end)
    makeColorPicker(Scroll, "Accent",      function() return Settings.AccentColor end, function(v)
        Settings.AccentColor = v
        Logo.TextColor3 = v
    end)
end

function buildKeybindsTab()
    local capturingKey = nil
    local keybindButtons = {}

    local function keyToString(k)
        if typeof(k) == "EnumItem" then return k.Name end
        return tostring(k)
    end

    for _, name in ipairs({ "AimHold", "AimToggle", "ESPToggle", "MenuToggle" }) do
        local card = makeCard(44)
        card.Size = UDim2.new(1, -8, 0, 44)

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -120, 1, 0)
        label.Position = UDim2.new(0, 12, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = KeybindLabels[name]
        label.TextColor3 = Color3.fromRGB(230, 235, 245)
        label.Font = Enum.Font.Gotham
        label.TextSize = 13
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = card

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 100, 0, 28)
        btn.Position = UDim2.new(1, -112, 0.5, -14)
        btn.BackgroundColor3 = Color3.fromRGB(50, 54, 68)
        btn.BorderSizePixel = 0
        btn.Text = keyToString(Keybinds[name])
        btn.TextColor3 = Settings.AccentColor
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 12
        btn.Parent = card
        round(btn, 6)

        keybindButtons[name] = btn

        btn.MouseButton1Click:Connect(function()
            capturingKey = name
            btn.Text = "press..."
            btn.BackgroundColor3 = Color3.fromRGB(0, 100, 170)
        end)
    end

    UserInputService.InputBegan:Connect(function(input, gp)
        if capturingKey then
            local newBind
            if input.UserInputType == Enum.UserInputType.Keyboard then
                newBind = input.KeyCode
            elseif table.find(KeybindsAllowedMouse, input.UserInputType) then
                newBind = input.UserInputType
            end
            if newBind then
                Keybinds[capturingKey] = newBind
                local btn = keybindButtons[capturingKey]
                btn.Text = (typeof(newBind) == "EnumItem" and newBind.Name) or tostring(newBind)
                btn.BackgroundColor3 = Color3.fromRGB(50, 54, 68)
                capturingKey = nil
            end
        end
    end)
end

-- ============ TAB INIT ============
createTab("ESP")
createTab("Aimbot")
createTab("Silent")
createTab("Colors")
createTab("Keybinds")

selectTab("ESP")

-- ============ HOTKEYS (só os 3) ============
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Keybinds.AimToggle or input.UserInputType == Keybinds.AimToggle then
        Settings.AimbotEnabled = not Settings.AimbotEnabled
    elseif input.KeyCode == Keybinds.ESPToggle or input.UserInputType == Keybinds.ESPToggle then
        Settings.ESPEnabled = not Settings.ESPEnabled
    elseif input.KeyCode == Keybinds.MenuToggle or input.UserInputType == Keybinds.MenuToggle then
        Main.Visible = not Main.Visible
    end
end)

print("[KANHA HUB v2.1] Carregado. F=Aimbot, H=ESP, RightShift=Menu.")

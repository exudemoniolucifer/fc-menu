-- Fearless Contract Hub v3 — UI "The Button" style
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
    ESPColor       = Color3.fromRGB(255, 42, 120),
    ESPTeamColor   = Color3.fromRGB(255, 200, 0),
    ESPMaxDistance = 600,

    AimbotEnabled  = true,
    AimFOV         = 120,
    AimSmoothness  = 0.35,
    AimBone        = "Head",
    AimVisibleOnly = true,
    ShowFOV        = true,
    FOVColor       = Color3.fromRGB(255, 42, 120),

    SilentAimEnabled = false,
    SilentHitChance  = 100,
    SilentFOV        = 200,

    -- Paleta
    AccentColor = Color3.fromRGB(255, 42, 120),
    BgColor     = Color3.fromRGB(10, 10, 12),
    PanelColor  = Color3.fromRGB(17, 17, 20),
    LineColor   = Color3.fromRGB(32, 32, 38),
    TextColor   = Color3.fromRGB(235, 235, 240),
    SubTextColor= Color3.fromRGB(138, 138, 150),
}

-- ==================== KEYBINDS (só os 4 principais) ====================
local Keybinds = {
    AimHold    = Enum.KeyCode.E,
    AimToggle  = Enum.KeyCode.F,
    ESPToggle  = Enum.KeyCode.H,
    MenuToggle = Enum.KeyCode.RightShift,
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
    c.CornerRadius = UDim.new(0, r or 6)
    c.Parent = obj
end

local function stroke(obj, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = obj
    return s
end

-- ==================== ROOT ====================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FearlessHubV3"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = CoreGui

local Window = Instance.new("Frame")
Window.Name = "Window"
Window.Size = UDim2.new(0, 760, 0, 500)
Window.Position = UDim2.new(0.5, -380, 0.5, -250)
Window.BackgroundColor3 = Settings.BgColor
Window.BorderSizePixel = 0
Window.Active = true
Window.ClipsDescendants = true
Window.Parent = ScreenGui
round(Window, 8)
stroke(Window, Color3.fromRGB(28, 28, 34), 1)

-- Sombra
local Shadow = Instance.new("ImageLabel")
Shadow.Size = UDim2.new(1, 60, 1, 60)
Shadow.Position = UDim2.new(0, -30, 0, -30)
Shadow.BackgroundTransparency = 1
Shadow.Image = "rbxassetid://6014261993"
Shadow.ImageColor3 = Color3.new(0, 0, 0)
Shadow.ImageTransparency = 0.4
Shadow.ScaleType = Enum.ScaleType.Slice
Shadow.SliceCenter = Rect.new(49, 49, 450, 450)
Shadow.ZIndex = 0
Shadow.Parent = Window

-- ============ TITLE BAR ============
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 42)
TitleBar.BackgroundColor3 = Settings.BgColor
TitleBar.BorderSizePixel = 0
TitleBar.Parent = Window

local TitleLine = Instance.new("Frame")
TitleLine.Size = UDim2.new(1, 0, 0, 1)
TitleLine.Position = UDim2.new(0, 0, 1, 0)
TitleLine.BackgroundColor3 = Settings.LineColor
TitleLine.BorderSizePixel = 0
TitleLine.Parent = TitleBar

local LogoDots = Instance.new("TextLabel")
LogoDots.Size = UDim2.new(0, 60, 1, 0)
LogoDots.Position = UDim2.new(0, 16, 0, 0)
LogoDots.BackgroundTransparency = 1
LogoDots.Text = "◇◆□"
LogoDots.TextColor3 = Settings.AccentColor
LogoDots.Font = Enum.Font.GothamBold
LogoDots.TextSize = 18
LogoDots.TextXAlignment = Enum.TextXAlignment.Left
LogoDots.Parent = TitleBar

local LogoText = Instance.new("TextLabel")
LogoText.Size = UDim2.new(0, 300, 1, 0)
LogoText.Position = UDim2.new(0, 82, 0, 0)
LogoText.BackgroundTransparency = 1
LogoText.Text = "FEARLESS HUB"
LogoText.TextColor3 = Settings.TextColor
LogoText.Font = Enum.Font.GothamBlack
LogoText.TextSize = 15
LogoText.TextXAlignment = Enum.TextXAlignment.Left
LogoText.Parent = TitleBar

local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.new(0, 30, 0, 26)
MinimizeBtn.Position = UDim2.new(1, -72, 0.5, -13)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
MinimizeBtn.BorderSizePixel = 0
MinimizeBtn.Text = "—"
MinimizeBtn.TextColor3 = Color3.fromRGB(200, 200, 210)
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.TextSize = 14
MinimizeBtn.Parent = TitleBar
round(MinimizeBtn, 6)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 26)
CloseBtn.Position = UDim2.new(1, -38, 0.5, -13)
CloseBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
CloseBtn.BorderSizePixel = 0
CloseBtn.Text = "×"
CloseBtn.TextColor3 = Color3.fromRGB(200, 200, 210)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 16
CloseBtn.Parent = TitleBar
round(CloseBtn, 6)

local collapsed = false
MinimizeBtn.MouseButton1Click:Connect(function()
    collapsed = not collapsed
    Window.Size = collapsed and UDim2.new(0, 760, 0, 42) or UDim2.new(0, 760, 0, 500)
end)

CloseBtn.MouseButton1Click:Connect(function()
    Window.Visible = not Window.Visible
end)

-- ============ SIDEBAR ============
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 170, 1, -42)
Sidebar.Position = UDim2.new(0, 0, 0, 42)
Sidebar.BackgroundColor3 = Settings.BgColor
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Window

local SideLine = Instance.new("Frame")
SideLine.Size = UDim2.new(0, 1, 1, 0)
SideLine.Position = UDim2.new(1, -1, 0, 0)
SideLine.BackgroundColor3 = Settings.LineColor
SideLine.BorderSizePixel = 0
SideLine.Parent = Sidebar

local TabList = Instance.new("Frame")
TabList.Size = UDim2.new(1, -16, 1, -16)
TabList.Position = UDim2.new(0, 8, 0, 8)
TabList.BackgroundTransparency = 1
TabList.Parent = Sidebar

local TabLayout = Instance.new("UIListLayout")
TabLayout.Padding = UDim.new(0, 2)
TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
TabLayout.Parent = TabList

-- ============ CONTENT ============
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -171, 1, -42)
Content.Position = UDim2.new(0, 171, 0, 42)
Content.BackgroundTransparency = 1
Content.Parent = Window

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, -40, 0, 70)
Header.Position = UDim2.new(0, 24, 0, 16)
Header.BackgroundTransparency = 1
Header.Parent = Content

local PageTitle = Instance.new("TextLabel")
PageTitle.Size = UDim2.new(1, 0, 0, 30)
PageTitle.Position = UDim2.new(0, 0, 0, 0)
PageTitle.BackgroundTransparency = 1
PageTitle.Text = "Visual"
PageTitle.TextColor3 = Settings.TextColor
PageTitle.Font = Enum.Font.GothamBold
PageTitle.TextSize = 24
PageTitle.TextXAlignment = Enum.TextXAlignment.Left
PageTitle.Parent = Header

local PageSub = Instance.new("TextLabel")
PageSub.Size = UDim2.new(1, 0, 0, 18)
PageSub.Position = UDim2.new(0, 0, 0, 34)
PageSub.BackgroundTransparency = 1
PageSub.Text = "Extra utilities"
PageSub.TextColor3 = Settings.SubTextColor
PageSub.Font = Enum.Font.Gotham
PageSub.TextSize = 12
PageSub.TextXAlignment = Enum.TextXAlignment.Left
PageSub.Parent = Header

local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -40, 1, -100)
Scroll.Position = UDim2.new(0, 24, 0, 92)
Scroll.BackgroundTransparency = 1
Scroll.BorderSizePixel = 0
Scroll.ScrollBarThickness = 4
Scroll.ScrollBarImageColor3 = Settings.AccentColor
Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
Scroll.Parent = Content

local ScrollLayout = Instance.new("UIListLayout")
ScrollLayout.Padding = UDim.new(0, 6)
ScrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
ScrollLayout.Parent = Scroll

-- ============ DRAG ============
do
    local dragging, dragStart, startPos
    TitleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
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
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            Window.Position = UDim2.new(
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

local function makeTabButton(name, icon)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 36)
    btn.BackgroundColor3 = Settings.BgColor
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = TabList
    round(btn, 6)

    local indicator = Instance.new("Frame")
    indicator.Size = UDim2.new(0, 3, 0, 20)
    indicator.Position = UDim2.new(0, 0, 0.5, -10)
    indicator.BackgroundColor3 = Settings.AccentColor
    indicator.BorderSizePixel = 0
    indicator.Visible = false
    indicator.Parent = btn
    round(indicator, 2)

    local ico = Instance.new("TextLabel")
    ico.Size = UDim2.new(0, 28, 1, 0)
    ico.Position = UDim2.new(0, 14, 0, 0)
    ico.BackgroundTransparency = 1
    ico.Text = icon
    ico.TextColor3 = Settings.SubTextColor
    ico.Font = Enum.Font.GothamBold
    ico.TextSize = 16
    ico.TextXAlignment = Enum.TextXAlignment.Center
    ico.Parent = btn

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -46, 1, 0)
    lbl.Position = UDim2.new(0, 46, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = name
    lbl.TextColor3 = Settings.SubTextColor
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = btn

    btn.MouseEnter:Connect(function()
        if CurrentTab ~= name then
            TweenService:Create(btn, TweenInfo.new(0.15), {
                BackgroundColor3 = Color3.fromRGB(20, 20, 25)
            }):Play()
        end
    end)
    btn.MouseLeave:Connect(function()
        if CurrentTab ~= name then
            TweenService:Create(btn, TweenInfo.new(0.15), {
                BackgroundColor3 = Settings.BgColor
            }):Play()
        end
    end)

    return btn, indicator, ico, lbl
end

local function selectTab(name)
    if CurrentTab == name then return end
    CurrentTab = name

    for tabName, data in pairs(Tabs) do
        local active = (tabName == name)
        data.indicator.Visible = active
        TweenService:Create(data.btn, TweenInfo.new(0.15), {
            BackgroundColor3 = active and Color3.fromRGB(30, 12, 22) or Settings.BgColor,
        }):Play()
        TweenService:Create(data.lbl, TweenInfo.new(0.15), {
            TextColor3 = active and Settings.TextColor or Settings.SubTextColor,
        }):Play()
        TweenService:Create(data.ico, TweenInfo.new(0.15), {
            TextColor3 = active and Settings.AccentColor or Settings.SubTextColor,
        }):Play()
    end

    clearContent()
    if name == "Visual" then
        PageTitle.Text = "Visual"
        PageSub.Text = "ESP and rendering"
        buildVisualTab()
    elseif name == "Combat" then
        PageTitle.Text = "Combat"
        PageSub.Text = "Aimbot and silent aim"
        buildCombatTab()
    elseif name == "Colors" then
        PageTitle.Text = "Colors"
        PageSub.Text = "Customize the palette"
        buildColorsTab()
    elseif name == "Keybinds" then
        PageTitle.Text = "Keybinds"
        PageSub.Text = "Rebind keys"
        buildKeybindsTab()
    end
end

local function createTab(name, icon)
    local btn, indicator, ico, lbl = makeTabButton(name, icon)
    Tabs[name] = { btn = btn, indicator = indicator, ico = ico, lbl = lbl }
    btn.MouseButton1Click:Connect(function() selectTab(name) end)
end

-- ============ WIDGETS ============

-- Row base (texto à esquerda, controles à direita)
local function makeRow(height)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, height or 40)
    row.BackgroundTransparency = 1
    row.Parent = Scroll
    return row
end

local function makeToggle(name, getter, setter, hasPlus, plusCallback)
    local row = makeRow(40)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -110, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Settings.TextColor
    label.Font = Enum.Font.Gotham
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    -- Plus button (opcional)
    if hasPlus then
        local plus = Instance.new("TextButton")
        plus.Size = UDim2.new(0, 26, 0, 24)
        plus.Position = UDim2.new(1, -100, 0.5, -12)
        plus.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
        plus.BorderSizePixel = 0
        plus.Text = "+"
        plus.TextColor3 = Color3.fromRGB(200, 200, 210)
        plus.Font = Enum.Font.GothamBold
        plus.TextSize = 14
        plus.AutoButtonColor = false
        plus.Parent = row
        round(plus, 5)
        plus.MouseButton1Click:Connect(function()
            if plusCallback then plusCallback() end
        end)
        plus.MouseEnter:Connect(function()
            TweenService:Create(plus, TweenInfo.new(0.1), {
                BackgroundColor3 = Color3.fromRGB(40, 40, 48)
            }):Play()
        end)
        plus.MouseLeave:Connect(function()
            TweenService:Create(plus, TweenInfo.new(0.1), {
                BackgroundColor3 = Color3.fromRGB(28, 28, 34)
            }):Play()
        end)
    end

    -- Pill switch
    local pill = Instance.new("Frame")
    pill.Size = UDim2.new(0, 40, 0, 20)
    pill.Position = UDim2.new(1, -46, 0.5, -10)
    pill.BackgroundColor3 = getter() and Settings.AccentColor or Color3.fromRGB(40, 40, 48)
    pill.BorderSizePixel = 0
    pill.Parent = row
    round(pill, 10)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = UDim2.new(0, getter() and 23 or 3, 0.5, -7)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.BorderSizePixel = 0
    knob.Parent = pill
    round(knob, 7)

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = row

    btn.MouseButton1Click:Connect(function()
        local new = not getter()
        setter(new)
        TweenService:Create(pill, TweenInfo.new(0.15), {
            BackgroundColor3 = new and Settings.AccentColor or Color3.fromRGB(40, 40, 48)
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.15), {
            Position = UDim2.new(0, new and 23 or 3, 0.5, -7)
        }):Play()
    end)
end

local function makeSlider(name, getter, setter, min, max, step, suffix)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 56)
    row.BackgroundTransparency = 1
    row.Parent = Scroll

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -60, 0, 22)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Settings.TextColor
    label.Font = Enum.Font.Gotham
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local valLabel = Instance.new("TextLabel")
    valLabel.Size = UDim2.new(0, 60, 0, 22)
    valLabel.Position = UDim2.new(1, -60, 0, 0)
    valLabel.BackgroundTransparency = 1
    valLabel.Text = tostring(getter()) .. (suffix or "")
    valLabel.TextColor3 = Settings.AccentColor
    valLabel.Font = Enum.Font.GothamBold
    valLabel.TextSize = 13
    valLabel.TextXAlignment = Enum.TextXAlignment.Right
    valLabel.Parent = row

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, 0, 0, 6)
    bar.Position = UDim2.new(0, 0, 0, 34)
    bar.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
    bar.BorderSizePixel = 0
    bar.Parent = row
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
    btn.Parent = row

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
end

local function makeDropdown(name, options, getter, setter)
    local row = makeRow(40)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -120, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Settings.TextColor
    label.Font = Enum.Font.Gotham
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local current = Instance.new("TextLabel")
    current.Size = UDim2.new(0, 100, 0, 24)
    current.Position = UDim2.new(1, -106, 0.5, -12)
    current.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
    current.Text = tostring(getter()) .. " ▾"
    current.TextColor3 = Settings.AccentColor
    current.Font = Enum.Font.GothamBold
    current.TextSize = 12
    current.Parent = row
    round(current, 5)

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = row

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
        list.Size = UDim2.new(0, 100, 0, #options * 28)
        list.Position = UDim2.new(1, -106, 1, 2)
        list.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
        list.BorderSizePixel = 0
        list.Parent = row
        list.ZIndex = 5
        round(list, 6)
        stroke(list, Settings.LineColor, 1)

        for i, opt in ipairs(options) do
            local optBtn = Instance.new("TextButton")
            optBtn.Size = UDim2.new(1, 0, 0, 28)
            optBtn.Position = UDim2.new(0, 0, 0, (i - 1) * 28)
            optBtn.BackgroundTransparency = 1
            optBtn.Text = opt
            optBtn.TextColor3 = Settings.TextColor
            optBtn.Font = Enum.Font.Gotham
            optBtn.TextSize = 12
            optBtn.AutoButtonColor = false
            optBtn.ZIndex = 6
            optBtn.Parent = list
            optBtn.MouseEnter:Connect(function()
                optBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
            end)
            optBtn.MouseLeave:Connect(function()
                optBtn.BackgroundColor3 = Color3.new(1, 1, 1)
                optBtn.BackgroundTransparency = 1
            end)
            optBtn.MouseButton1Click:Connect(function()
                setter(opt)
                current.Text = opt .. " ▾"
                if list then list:Destroy() end
                open = false
            end)
        end
    end)
end

local function makeColorPicker(name, getter, setter)
    local row = makeRow(40)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -70, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Settings.TextColor
    label.Font = Enum.Font.Gotham
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local swatch = Instance.new("Frame")
    swatch.Size = UDim2.new(0, 40, 0, 22)
    swatch.Position = UDim2.new(1, -46, 0.5, -11)
    swatch.BackgroundColor3 = getter()
    swatch.BorderSizePixel = 0
    swatch.Parent = row
    round(swatch, 5)
    stroke(swatch, Color3.fromRGB(60, 60, 70), 1)

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = row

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
        panel.Size = UDim2.new(0, 240, 0, 130)
        panel.Position = UDim2.new(1, -240, 1, 4)
        panel.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
        panel.BorderSizePixel = 0
        panel.Parent = row
        panel.ZIndex = 10
        round(panel, 8)
        stroke(panel, Settings.LineColor, 1)

        local function sliderRow(labelText, y, curVal, setV)
            local l = Instance.new("TextLabel")
            l.Size = UDim2.new(0, 20, 0, 24)
            l.Position = UDim2.new(0, 12, 0, y)
            l.BackgroundTransparency = 1
            l.Text = labelText
            l.TextColor3 = Settings.SubTextColor
            l.Font = Enum.Font.GothamBold
            l.TextSize = 12
            l.Parent = panel
            l.ZIndex = 11

            local bar = Instance.new("Frame")
            bar.Size = UDim2.new(1, -50, 0, 5)
            bar.Position = UDim2.new(0, 38, 0, y + 10)
            bar.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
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
            local c = Color3.fromRGB(r, g, b)
            setter(c)
            swatch.BackgroundColor3 = c
        end)
        sliderRow("G", 45, g, function(v)
            g = v
            local c = Color3.fromRGB(r, g, b)
            setter(c)
            swatch.BackgroundColor3 = c
        end)
        sliderRow("B", 80, b, function(v)
            b = v
            local c = Color3.fromRGB(r, g, b)
            setter(c)
            swatch.BackgroundColor3 = c
        end)
    end)
end

-- ============ TAB BUILDERS ============
function buildVisualTab()
    makeToggle("ESP",        function() return Settings.ESPEnabled end,  function(v) Settings.ESPEnabled = v end, true, function()
        Settings.ESPEnabled = not Settings.ESPEnabled
    end)
    makeToggle("Box",        function() return Settings.ESPBox end,      function(v) Settings.ESPBox = v end)
    makeToggle("Name",       function() return Settings.ESPName end,     function(v) Settings.ESPName = v end)
    makeToggle("Health",     function() return Settings.ESPHealth end,   function(v) Settings.ESPHealth = v end)
    makeToggle("Distance",   function() return Settings.ESPDistance end, function(v) Settings.ESPDistance = v end)
    makeToggle("Tracers",    function() return Settings.ESPTracers end,  function(v) Settings.ESPTracers = v end)
    makeToggle("Skeleton",   function() return Settings.ESPSkeleton end, function(v) Settings.ESPSkeleton = v end)
    makeToggle("Show FOV",   function() return Settings.ShowFOV end,     function(v) Settings.ShowFOV = v end)
    makeSlider("Max Distance", function() return Settings.ESPMaxDistance end, function(v) Settings.ESPMaxDistance = v end, 100, 3000, 50, "m")
end

function buildCombatTab()
    makeToggle("Aimbot",       function() return Settings.AimbotEnabled end,  function(v) Settings.AimbotEnabled = v end, true, function()
        Settings.AimbotEnabled = not Settings.AimbotEnabled
    end)
    makeToggle("Silent Aim",   function() return Settings.SilentAimEnabled end, function(v) Settings.SilentAimEnabled = v end)
    makeToggle("Visible Only", function() return Settings.AimVisibleOnly end, function(v) Settings.AimVisibleOnly = v end)

    makeSlider("FOV",       function() return Settings.AimFOV end,        function(v) Settings.AimFOV = v end,        10, 600, 5, "px")
    makeSlider("Power",     function() return Settings.AimSmoothness end, function(v) Settings.AimSmoothness = v end, 0.05, 1.0, 0.05, "")
    makeDropdown("Target Bone", {"Head", "Torso"}, function() return Settings.AimBone end, function(v) Settings.AimBone = v end)

    makeSlider("Silent FOV", function() return Settings.SilentFOV end,       function(v) Settings.SilentFOV = v end,       10, 600, 5, "px")
    makeSlider("Hit Chance", function() return Settings.SilentHitChance end, function(v) Settings.SilentHitChance = v end, 0, 100, 5, "%")
end

function buildColorsTab()
    makeColorPicker("ESP Visible", function() return Settings.ESPColor end, function(v) Settings.ESPColor = v end)
    makeColorPicker("ESP Team",    function() return Settings.ESPTeamColor end, function(v) Settings.ESPTeamColor = v end)
    makeColorPicker("FOV Circle",  function() return Settings.FOVColor end, function(v) Settings.FOVColor = v end)
    makeColorPicker("Accent",      function() return Settings.AccentColor end, function(v)
        Settings.AccentColor = v
        LogoDots.TextColor3 = v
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
        local row = makeRow(40)

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -130, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = KeybindLabels[name]
        label.TextColor3 = Settings.TextColor
        label.Font = Enum.Font.Gotham
        label.TextSize = 14
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = row

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 110, 0, 26)
        btn.Position = UDim2.new(1, -116, 0.5, -13)
        btn.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
        btn.BorderSizePixel = 0
        btn.Text = keyToString(Keybinds[name])
        btn.TextColor3 = Settings.AccentColor
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 12
        btn.AutoButtonColor = false
        btn.Parent = row
        round(btn, 5)

        keybindButtons[name] = btn

        btn.MouseButton1Click:Connect(function()
            capturingKey = name
            btn.Text = "press..."
            btn.BackgroundColor3 = Color3.fromRGB(60, 20, 40)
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
                btn.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
                capturingKey = nil
            end
        end
    end)
end

-- ============ TAB INIT ============
createTab("Visual", "◉")
createTab("Combat", "✛")
createTab("Colors", "◈")
createTab("Keybinds", "⌘")

selectTab("Visual")

-- ============ HOTKEYS ============
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Keybinds.AimToggle or input.UserInputType == Keybinds.AimToggle then
        Settings.AimbotEnabled = not Settings.AimbotEnabled
    elseif input.KeyCode == Keybinds.ESPToggle or input.UserInputType == Keybinds.ESPToggle then
        Settings.ESPEnabled = not Settings.ESPEnabled
    elseif input.KeyCode == Keybinds.MenuToggle or input.UserInputType == Keybinds.MenuToggle then
        Window.Visible = not Window.Visible
    end
end)

print("[FEARLESS HUB v3] Carregado. F=Aimbot, H=ESP, RightShift=Menu.")

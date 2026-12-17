-- Fearless Contract Hub | Tudo configurável: teclas, cores, aimbot, ESP, silent
-- Kanha edition

if game.GameId ~= 10768266283 then
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "Erro",
        Text = "Este script só funciona no Fearless Contract.",
        Duration = 5
    })
    return
end

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local Workspace         = game:GetService("Workspace")
local CoreGui           = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera      = Workspace.CurrentCamera

-- ==================== SETTINGS ====================
local Settings = {
    -- ESP
    ESPEnabled     = true,
    ESPBox         = true,
    ESPName        = true,
    ESPHealth      = true,
    ESPDistance    = true,
    ESPTracers     = true,
    ESPSkeleton    = true,
    ESPColor       = Color3.fromRGB(0, 255, 0),
    ESPTeamColor   = Color3.fromRGB(255, 255, 0),
    ESPMaxDistance = 600,

    -- Aimbot
    AimbotEnabled  = true,
    AimFOV         = 120,
    AimSmoothness  = 0.35,   -- 0.1 lento .. 1.0 instantâneo
    AimBone        = "Head", -- "Head" ou "Torso"
    AimVisibleOnly = true,
    ShowFOV        = true,
    FOVColor       = Color3.fromRGB(255, 0, 0),

    -- Silent Aim
    SilentAimEnabled = false,
    SilentHitChance  = 100,
    SilentFOV        = 200,

    -- Cores do menu
    MenuColor   = Color3.fromRGB(30, 30, 30),
    AccentColor = Color3.fromRGB(0, 170, 255),
}

-- ==================== KEYBINDS (tudo configurável) ====================
local Keybinds = {
    AimHold          = Enum.KeyCode.E,               -- segurar pra puxar aimbot
    AimToggle        = Enum.KeyCode.F,               -- liga/desliga aimbot
    SilentToggle     = Enum.KeyCode.G,               -- liga/desliga silent aim
    ESPToggle        = Enum.KeyCode.H,               -- liga/desliga ESP
    TracersToggle    = Enum.KeyCode.J,               -- liga/desliga tracers
    SkeletonToggle   = Enum.KeyCode.K,               -- liga/desliga skeleton
    ModeToggle       = Enum.KeyCode.T,               -- alterna aimbot <-> silent
    MenuToggle       = Enum.KeyCode.RightShift,      -- esconde/mostra menu
    PowerUp          = Enum.KeyCode.Equals,          -- aumenta potência +0.05
    PowerDown        = Enum.KeyCode.Minus,           -- diminui potência -0.05
}

-- Enum.UserInputType também funciona (MouseButton2 etc)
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

        -- Box
        local boxHeight = math.abs(headPos.Y - rootPos.Y) * 2.2
        local boxWidth  = boxHeight * 0.6
        objs.box.Size     = Vector2.new(boxWidth, boxHeight)
        objs.box.Position = Vector2.new(rootPos.X - boxWidth / 2, rootPos.Y - boxHeight / 2)
        objs.box.Color    = color
        objs.box.Visible  = Settings.ESPBox

        -- Nome
        objs.name.Text     = player.Name
        objs.name.Position = Vector2.new(rootPos.X, rootPos.Y - boxHeight / 2 - 18)
        objs.name.Color    = color
        objs.name.Visible  = Settings.ESPName

        -- Health
        local pct = hum.Health / math.max(hum.MaxHealth, 1)
        objs.health.Size     = Vector2.new(3, boxHeight * pct)
        objs.health.Position = Vector2.new(
            rootPos.X - boxWidth / 2 - 6,
            rootPos.Y + boxHeight / 2 - boxHeight * pct
        )
        objs.health.Color    = Color3.fromRGB(255 * (1 - pct), 255 * pct, 0)
        objs.health.Visible  = Settings.ESPHealth

        -- Distância
        objs.distance.Text     = math.floor(dist) .. "m"
        objs.distance.Position = Vector2.new(rootPos.X, rootPos.Y + boxHeight / 2 + 4)
        objs.distance.Color    = color
        objs.distance.Visible  = Settings.ESPDistance

        -- Tracer
        objs.tracer.From    = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
        objs.tracer.To      = Vector2.new(rootPos.X, rootPos.Y)
        objs.tracer.Color   = color
        objs.tracer.Visible = Settings.ESPTracers

        -- Skeleton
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
                {"Head","Torso"},
                {"Torso","LeftArm"},
                {"Torso","RightArm"},
                {"Torso","LeftLeg"},
                {"Torso","RightLeg"},
                {"LeftArm","LeftLeg"},
                {"RightArm","RightLeg"},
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

-- ==================== KEY PRESSED HANDLERS ====================
local function isBindPressed(bind)
    if typeof(bind) == "EnumItem" and bind.EnumType == Enum.KeyCode then
        return UserInputService:IsKeyDown(bind)
    elseif typeof(bind) == "EnumItem" and bind.EnumType == Enum.UserInputType then
        return UserInputService:IsMouseButtonPressed(bind)
    end
    return false
end

-- ==================== LOOP ====================
RunService.RenderStepped:Connect(function()
    fovCircle.Position = UserInputService:GetMouseLocation()
    fovCircle.Radius   = Settings.AimFOV
    fovCircle.Color    = Settings.FOVColor
    fovCircle.Visible  = Settings.ShowFOV and (Settings.AimbotEnabled or Settings.SilentAimEnabled)

    updateESP()

    -- Aimbot
    if Settings.AimbotEnabled and isBindPressed(Keybinds.AimHold) then
        local target = getClosestTarget(Settings.AimFOV)
        if target then
            aimAt(target, Settings.AimSmoothness)
        end
    end

    -- Silent Aim (sempre ativo enquanto ligado)
    if Settings.SilentAimEnabled then
        local target = getClosestTarget(Settings.SilentFOV)
        if target then
            silentAimAt(target)
        end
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

-- ==================== MENU ====================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FearlessHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = CoreGui

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 340, 0, 520)
Main.Position = UDim2.new(0.5, -170, 0.5, -260)
Main.BackgroundColor3 = Settings.MenuColor
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 32)
Title.BackgroundColor3 = Settings.AccentColor
Title.BorderSizePixel = 0
Title.Text = "  Fearless Contract Hub"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Main

-- Container de scroll
local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -12, 1, -40)
Scroll.Position = UDim2.new(0, 6, 0, 36)
Scroll.BackgroundTransparency = 1
Scroll.BorderSizePixel = 0
Scroll.ScrollBarThickness = 4
Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
Scroll.Parent = Main

local List = Instance.new("UIListLayout")
List.Padding = UDim.new(0, 6)
List.SortOrder = Enum.SortOrder.LayoutOrder
List.Parent = Scroll

local function addLabel(text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -8, 0, 22)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.fromRGB(180, 200, 255)
    l.Font = Enum.Font.GothamBold
    l.TextSize = 13
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = Scroll
    return l
end

local function addButton(text, onClick)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -8, 0, 30)
    b.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    b.BorderSizePixel = 0
    b.Text = text
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.Gotham
    b.TextSize = 14
    b.Parent = Scroll
    b.MouseButton1Click:Connect(onClick)
    return b
end

local function addToggle(name, getter, setter)
    local b
    b = addButton("", function()
        setter(not getter())
        b.Text = name .. ": " .. (getter() and "ON" or "OFF")
    end)
    b.Text = name .. ": " .. (getter() and "ON" or "OFF")
    return b
end

-- ================ TOGGLES ================
addLabel("── Features ──")
addToggle("ESP",          function() return Settings.ESPEnabled end,      function(v) Settings.ESPEnabled = v end)
addToggle("Box",          function() return Settings.ESPBox end,          function(v) Settings.ESPBox = v end)
addToggle("Name",         function() return Settings.ESPName end,         function(v) Settings.ESPName = v end)
addToggle("Health",       function() return Settings.ESPHealth end,       function(v) Settings.ESPHealth = v end)
addToggle("Distance",     function() return Settings.ESPDistance end,     function(v) Settings.ESPDistance = v end)
addToggle("Tracers",      function() return Settings.ESPTracers end,      function(v) Settings.ESPTracers = v end)
addToggle("Skeleton",     function() return Settings.ESPSkeleton end,     function(v) Settings.ESPSkeleton = v end)
addToggle("Aimbot",       function() return Settings.AimbotEnabled end,   function(v) Settings.AimbotEnabled = v end)
addToggle("Silent Aim",   function() return Settings.SilentAimEnabled end,function(v) Settings.SilentAimEnabled = v end)
addToggle("Visible Only", function() return Settings.AimVisibleOnly end,  function(v) Settings.AimVisibleOnly = v end)
addToggle("Show FOV",     function() return Settings.ShowFOV end,         function(v) Settings.ShowFOV = v end)

-- ================ SLIDERS ================
addLabel("── Ajustes ──")

local function addSlider(name, getter, setter, step, min, max)
    local label = addLabel(name .. ": " .. tostring(getter()))
    local minus = Instance.new("TextButton")
    minus.Size = UDim2.new(0, 30, 0, 26)
    minus.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    minus.Text = "-"
    minus.TextColor3 = Color3.new(1, 1, 1)
    minus.Font = Enum.Font.GothamBold
    minus.Parent = Scroll

    local plus = Instance.new("TextButton")
    plus.Size = UDim2.new(0, 30, 0, 26)
    plus.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    plus.Text = "+"
    plus.TextColor3 = Color3.new(1, 1, 1)
    plus.Font = Enum.Font.GothamBold
    plus.Parent = Scroll

    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 26)
    row.BackgroundTransparency = 1
    row.Parent = Scroll

    minus.Parent = row
    plus.Parent  = row
    minus.Position = UDim2.new(0, 0, 0, 0)
    plus.Position  = UDim2.new(1, -30, 0, 0)

    local val = Instance.new("TextLabel")
    val.Size = UDim2.new(1, -70, 1, 0)
    val.Position = UDim2.new(0, 35, 0, 0)
    val.BackgroundTransparency = 1
    val.Text = tostring(getter())
    val.TextColor3 = Color3.new(1, 1, 1)
    val.Font = Enum.Font.Gotham
    val.TextSize = 13
    val.Parent = row

    local function refresh()
        val.Text = tostring(getter())
        label.Text = name .. ": " .. tostring(getter())
    end

    minus.MouseButton1Click:Connect(function()
        local v = math.max(min, getter() - step)
        setter(v)
        refresh()
    end)
    plus.MouseButton1Click:Connect(function()
        local v = math.min(max, getter() + step)
        setter(v)
        refresh()
    end)
end

addSlider("FOV",        function() return Settings.AimFOV end,        function(v) Settings.AimFOV = v end,        5,  10, 600)
addSlider("Silent FOV", function() return Settings.SilentFOV end,     function(v) Settings.SilentFOV = v end,     5,  10, 600)
addSlider("Potência",   function() return Settings.AimSmoothness end, function(v) Settings.AimSmoothness = v end, 0.05, 0.05, 1.0)
addSlider("Hit %",      function() return Settings.SilentHitChance end,function(v) Settings.SilentHitChance = v end, 5, 0, 100)
addSlider("Distância",  function() return Settings.ESPMaxDistance end,function(v) Settings.ESPMaxDistance = v end, 50, 100, 3000)

-- ================ KEYBINDS ================
addLabel("── Teclas (clique e aperte a nova) ──")

local capturingKey = nil
local keybindButtons = {}

local function keyToString(k)
    if typeof(k) == "EnumItem" then
        return k.Name
    end
    return tostring(k)
end

local function refreshKeybindLabels()
    for name, btn in pairs(keybindButtons) do
        btn.Text = name .. ": " .. keyToString(Keybinds[name])
    end
end

local function makeKeybindButton(name)
    local b = addButton(name .. ": " .. keyToString(Keybinds[name]), function()
        capturingKey = name
        b.Text = name .. ": [aperte uma tecla...]"
        b.BackgroundColor3 = Color3.fromRGB(0, 120, 200)
    end)
    keybindButtons[name] = b
    return b
end

for _, name in ipairs({
    "AimHold","AimToggle","SilentToggle","ESPToggle",
    "TracersToggle","SkeletonToggle","ModeToggle","MenuToggle",
    "PowerUp","PowerDown"
}) do
    makeKeybindButton(name)
end

-- Captura de tecla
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
            btn.Text = capturingKey .. ": " .. keyToString(newBind)
            btn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
            capturingKey = nil
        end
        return
    end
    if gp then return end

    -- Toggles por tecla
    if input.KeyCode == Keybinds.AimToggle or input.UserInputType == Keybinds.AimToggle then
        Settings.AimbotEnabled = not Settings.AimbotEnabled
    elseif input.KeyCode == Keybinds.SilentToggle or input.UserInputType == Keybinds.SilentToggle then
        Settings.SilentAimEnabled = not Settings.SilentAimEnabled
    elseif input.KeyCode == Keybinds.ESPToggle or input.UserInputType == Keybinds.ESPToggle then
        Settings.ESPEnabled = not Settings.ESPEnabled
    elseif input.KeyCode == Keybinds.TracersToggle or input.UserInputType == Keybinds.TracersToggle then
        Settings.ESPTracers = not Settings.ESPTracers
    elseif input.KeyCode == Keybinds.SkeletonToggle or input.UserInputType == Keybinds.SkeletonToggle then
        Settings.ESPSkeleton = not Settings.ESPSkeleton
    elseif input.KeyCode == Keybinds.ModeToggle or input.UserInputType == Keybinds.ModeToggle then
        if Settings.AimbotEnabled then
            Settings.AimbotEnabled = false
            Settings.SilentAimEnabled = true
        else
            Settings.AimbotEnabled = true
            Settings.SilentAimEnabled = false
        end
    elseif input.KeyCode == Keybinds.MenuToggle or input.UserInputType == Keybinds.MenuToggle then
        Main.Visible = not Main.Visible
    elseif input.KeyCode == Keybinds.PowerUp or input.UserInputType == Keybinds.PowerUp then
        Settings.AimSmoothness = math.min(1.0, Settings.AimSmoothness + 0.05)
    elseif input.KeyCode == Keybinds.PowerDown or input.UserInputType == Keybinds.PowerDown then
        Settings.AimSmoothness = math.max(0.05, Settings.AimSmoothness - 0.05)
    end
end)

print("[Fearless Contract Hub] Carregado. Teclas configuráveis pelo menu.")

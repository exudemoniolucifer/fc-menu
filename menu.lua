--[[
    Fearless Contract — Menu v4.0 (AIMBOT ULTRA)
    Fixed syntax. Rebuilt bind system. Enhanced aimbot.
]]

local CONFIG = {
    -- Menu
    MenuKey        = Enum.KeyCode.RightShift,
    MenuVisible    = true,
    Accent         = Color3.fromRGB(0, 200, 255),
    AccentDark     = Color3.fromRGB(14, 14, 18),
    AccentPanel    = Color3.fromRGB(24, 24, 32),
    AccentSide     = Color3.fromRGB(18, 18, 24),
    AccentText     = Color3.fromRGB(230, 230, 235),

    -- Aimbot
    AimbotEnabled   = false,
    AimbotBindType  = "key",        -- "key" | "mouse4" | "mouse5"
    AimbotKey       = Enum.KeyCode.E,
    AimbotMode      = "hold",       -- "hold" | "toggle"
    AimbotFOV       = 120,
    AimbotSmooth    = 0.22,
    AimbotPower     = 1.0,          -- 0.1 .. 3.0 (multiplier on speed)
    AimbotTarget    = "Head",       -- "Head" | "Neck" | "Chest" | "Nearest" | "Priority"
    AimbotTeamCheck = true,
    AimbotWallCheck = false,
    AimbotPrediction = true,
    AimbotPredFactor = 1.0,
    AimbotGravity   = false,
    AimbotMaxDist   = 2000,
    AimbotRCS       = false,
    AimbotRCSFactor = 0.5,
    AimbotRandomize = false,
    AimbotRandomizeAmt = 0.3,
    AimbotSilent    = false,        -- mouse-move style
    AimbotFOVShape  = "circle",     -- "circle" | "box"

    -- ESP
    ESPEnabled     = false,
    ESPBox         = true,
    ESPName        = true,
    ESPHealth      = true,
    ESPDistance    = true,
    ESPTracer      = false,
    ESPSkeleton    = false,
    ESPTeamColor   = true,
    ESPColor       = Color3.fromRGB(0, 255, 160),
    ESPEnemyColor  = Color3.fromRGB(255, 70, 70),
    ESPTeamCol     = Color3.fromRGB(120, 120, 120),
    ESPBoxThickness= 1.5,
    ESPSkeletonThick= 1.5,

    -- FOV Circle
    FOVCircle      = true,
    FOVColor       = Color3.fromRGB(0, 200, 255),
    FOVThickness   = 1.5,
    FOVFilled      = false,

    -- Movement
    SpeedEnabled   = false,
    SpeedValue     = 32,
    JumpEnabled    = false,
    JumpValue      = 80,
}

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UserInput    = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Camera       = workspace.CurrentCamera
local LP           = Players.LocalPlayer

local HAS_DRAWING = (typeof(Drawing) == "table" and Drawing.new ~= nil)

-- ============================================================
--  UI HELPERS
-- ============================================================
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

-- ============================================================
--  UI ROOT
-- ============================================================
local menuGui = Instance.new("ScreenGui")
menuGui.Name = "FC_Menu"
menuGui.ResetOnSpawn = false
menuGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local uiParentOk, uiParent = pcall(function()
    if gethui then return gethui() end
    return game:GetService("CoreGui")
end)
menuGui.Parent = uiParentOk and uiParent or LP:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, 600, 0, 540)
main.Position = UDim2.new(0, 40, 0, 40)
main.BackgroundColor3 = CONFIG.AccentDark
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = menuGui
corner(main, 12)
local mainStroke = stroke(main, Color3.fromRGB(60, 60, 80), 1, 0.3)

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 160, 1, 0)
sidebar.BackgroundColor3 = CONFIG.AccentSide
sidebar.BorderSizePixel = 0
sidebar.ZIndex = 2
sidebar.Parent = main
corner(sidebar, 12)

local logo = Instance.new("TextLabel")
logo.Size = UDim2.new(1, -16, 0, 44)
logo.Position = UDim2.new(0, 8, 0, 12)
logo.BackgroundTransparency = 1
logo.Text = "FEARLESS"
logo.TextColor3 = CONFIG.Accent
logo.Font = Enum.Font.GothamBlack
logo.TextSize = 16
logo.TextXAlignment = Enum.TextXAlignment.Left
logo.ZIndex = 3
logo.Parent = sidebar

local subLogo = Instance.new("TextLabel")
subLogo.Size = UDim2.new(1, -16, 0, 14)
subLogo.Position = UDim2.new(0, 8, 0, 56)
subLogo.BackgroundTransparency = 1
subLogo.Text = "CONTRACT // v4.0"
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
header.Size = UDim2.new(1, -160, 0, 44)
header.Position = UDim2.new(0, 160, 0, 0)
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
headerDiv.Size = UDim2.new(1, -180, 0, 1)
headerDiv.Position = UDim2.new(0, 176, 0, 44)
headerDiv.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
headerDiv.BorderSizePixel = 0
headerDiv.ZIndex = 3
headerDiv.Parent = main

local content = Instance.new("ScrollingFrame")
content.Size = UDim2.new(1, -176, 1, -60)
content.Position = UDim2.new(0, 168, 0, 52)
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.CanvasSize = UDim2.new(0, 0, 0, 0)
content.AutomaticCanvasSize = Enum.AutomaticSize.Y
content.ScrollBarThickness = 3
content.ScrollBarImageColor3 = CONFIG.Accent
content.ZIndex = 3
content.Parent = main

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 8)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = content

-- Theme registry so color pickers can hot-swap colors
local THEME = {
    Accent      = CONFIG.Accent,
    AccentPanel = CONFIG.AccentPanel,
    AccentSide  = CONFIG.AccentSide,
    AccentDark  = CONFIG.AccentDark,
    AccentText  = CONFIG.AccentText,
}
local themeListeners = {}

local function onTheme(key, fn)
    if not themeListeners[key] then themeListeners[key] = {} end
    table.insert(themeListeners[key], fn)
end

local function applyTheme(key, color)
    THEME[key] = color
    if themeListeners[key] then
        for _, fn in ipairs(themeListeners[key]) do
            pcall(fn, color)
        end
    end
end

-- ============================================================
--  WIDGETS
-- ============================================================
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
    holder.BackgroundColor3 = CONFIG.AccentPanel
    holder.BorderSizePixel = 0
    holder.Parent = content
    corner(holder, 8)
    local holderStroke = stroke(holder, Color3.fromRGB(45, 45, 62), 1, 0.3)

    onTheme("AccentPanel", function(c) holder.BackgroundColor3 = c end)
    onTheme("Accent", function(c) holderStroke.Color = c end)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -70, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = CONFIG.AccentText
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 2
    lbl.Parent = holder
    onTheme("AccentText", function(c) lbl.TextColor3 = c end)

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
            track.BackgroundColor3 = THEME.Accent
            knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            TweenService:Create(knob, info, {Position = UDim2.new(1, -16, 0.5, -7)}):Play()
            holderStroke.Transparency = 0.2
        else
            track.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
            knob.BackgroundColor3 = Color3.fromRGB(150, 150, 165)
            TweenService:Create(knob, info, {Position = UDim2.new(0, 2, 0.5, -7)}):Play()
            holderStroke.Transparency = 0.3
        end
    end

    refresh()

    btn.MouseEnter:Connect(function()
        TweenService:Create(holder, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(30, 30, 40)}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(holder, TweenInfo.new(0.15), {BackgroundColor3 = THEME.AccentPanel}):Play()
    end)
    btn.MouseButton1Click:Connect(function()
        state = not state
        refresh()
        onChange(state)
    end)

    return holder
end

local function makeSlider(label, min, max, initial, decimals, onChange)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, -8, 0, 52)
    holder.BackgroundColor3 = CONFIG.AccentPanel
    holder.BorderSizePixel = 0
    holder.Parent = content
    corner(holder, 8)
    stroke(holder, Color3.fromRGB(45, 45, 62), 1, 0.3)
    onTheme("AccentPanel", function(c) holder.BackgroundColor3 = c end)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -90, 0, 20)
    lbl.Position = UDim2.new(0, 14, 0, 4)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = CONFIG.AccentText
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 2
    lbl.Parent = holder
    onTheme("AccentText", function(c) lbl.TextColor3 = c end)

    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.new(0, 70, 0, 20)
    valLbl.Position = UDim2.new(1, -80, 0, 4)
    valLbl.BackgroundTransparency = 1
    valLbl.Text = string.format("%." .. (decimals or 0) .. "f", initial)
    valLbl.TextColor3 = THEME.Accent
    valLbl.Font = Enum.Font.GothamBold
    valLbl.TextSize = 12
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.ZIndex = 2
    valLbl.Parent = holder
    onTheme("Accent", function(c) valLbl.TextColor3 = c end)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -28, 0, 4)
    bar.Position = UDim2.new(0, 14, 0, 34)
    bar.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
    bar.BorderSizePixel = 0
    bar.ZIndex = 2
    bar.Parent = holder
    corner(bar, 2)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((initial - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = THEME.Accent
    fill.BorderSizePixel = 0
    fill.ZIndex = 3
    fill.Parent = bar
    corner(fill, 2)
    onTheme("Accent", function(c) fill.BackgroundColor3 = c end)

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.ZIndex = 10
    btn.Parent = holder

    local value = initial
    local dragging = false

    local function setFromX(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        value = min + (max - min) * rel
        if decimals and decimals > 0 then
            local mult = 10 ^ decimals
            value = math.floor(value * mult + 0.5) / mult
        else
            value = math.floor(value + 0.5)
        end
        fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
        valLbl.Text = string.format("%." .. (decimals or 0) .. "f", value)
        onChange(value)
    end

    btn.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            setFromX(inp.Position.X)
        end
    end)
    UserInput.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    UserInput.InputChanged:Connect(function(inp)
        if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
            setFromX(inp.Position.X)
        end
    end)

    return holder
end

local function makeDropdown(label, options, initial, onChange)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, -8, 0, 36)
    holder.BackgroundColor3 = CONFIG.AccentPanel
    holder.BorderSizePixel = 0
    holder.Parent = content
    corner(holder, 8)
    stroke(holder, Color3.fromRGB(45, 45, 62), 1, 0.3)
    onTheme("AccentPanel", function(c) holder.BackgroundColor3 = c end)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -130, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = CONFIG.AccentText
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 2
    lbl.Parent = holder
    onTheme("AccentText", function(c) lbl.TextColor3 = c end)

    local cur = Instance.new("TextLabel")
    cur.Size = UDim2.new(0, 90, 0, 22)
    cur.Position = UDim2.new(1, -100, 0.5, -11)
    cur.BackgroundColor3 = THEME.Accent
    cur.Text = initial
    cur.TextColor3 = Color3.fromRGB(255, 255, 255)
    cur.Font = Enum.Font.GothamBold
    cur.TextSize = 11
    cur.ZIndex = 3
    cur.Parent = holder
    corner(cur, 5)
    onTheme("Accent", function(c) cur.BackgroundColor3 = c end)

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.ZIndex = 10
    btn.Parent = holder

    local state = initial
    btn.MouseButton1Click:Connect(function()
        for i, opt in ipairs(options) do
            if opt == state then
                state = options[(i % #options) + 1]
                break
            end
        end
        cur.Text = state
        onChange(state)
    end)

    return holder
end

local function makeColorPicker(label, initial, onChange)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, -8, 0, 36)
    holder.BackgroundColor3 = CONFIG.AccentPanel
    holder.BorderSizePixel = 0
    holder.Parent = content
    corner(holder, 8)
    stroke(holder, Color3.fromRGB(45, 45, 62), 1, 0.3)
    onTheme("AccentPanel", function(c) holder.BackgroundColor3 = c end)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -70, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = CONFIG.AccentText
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 2
    lbl.Parent = holder
    onTheme("AccentText", function(c) lbl.TextColor3 = c end)

    local swatch = Instance.new("Frame")
    swatch.Size = UDim2.new(0, 44, 0, 22)
    swatch.Position = UDim2.new(1, -52, 0.5, -11)
    swatch.BackgroundColor3 = initial
    swatch.BorderSizePixel = 0
    swatch.ZIndex = 3
    swatch.Parent = holder
    corner(swatch, 5)

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.ZIndex = 10
    btn.Parent = holder

    local h, s, v = initial:ToHSV()
    btn.MouseButton1Click:Connect(function()
        h = (h + 0.13) % 1
        local col = Color3.fromHSV(h, s, v)
        swatch.BackgroundColor3 = col
        onChange(col)
    end)

    return holder
end

-- ============================================================
--  GLOBAL BIND SYSTEM
-- ============================================================
local PENDING_BIND = nil -- { label = TextLabel, callback = function(key, type) }

local function makeBindRow(label, getInitial, onCapture)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, -8, 0, 36)
    holder.BackgroundColor3 = CONFIG.AccentPanel
    holder.BorderSizePixel = 0
    holder.Parent = content
    corner(holder, 8)
    stroke(holder, Color3.fromRGB(45, 45, 62), 1, 0.3)
    onTheme("AccentPanel", function(c) holder.BackgroundColor3 = c end)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -110, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = CONFIG.AccentText
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 2
    lbl.Parent = holder
    onTheme("AccentText", function(c) lbl.TextColor3 = c end)

    local kbKey = Instance.new("TextLabel")
    kbKey.Size = UDim2.new(0, 76, 0, 22)
    kbKey.Position = UDim2.new(1, -88, 0.5, -11)
    kbKey.BackgroundColor3 = THEME.Accent
    kbKey.BorderSizePixel = 0
    kbKey.Text = getInitial()
    kbKey.TextColor3 = Color3.fromRGB(255, 255, 255)
    kbKey.Font = Enum.Font.GothamBold
    kbKey.TextSize = 11
    kbKey.ZIndex = 3
    kbKey.Parent = holder
    corner(kbKey, 5)
    onTheme("Accent", function(c) kbKey.BackgroundColor3 = c end)

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.ZIndex = 10
    btn.Parent = holder

    local function setDisplay(text)
        kbKey.Text = text
        kbKey.BackgroundColor3 = THEME.Accent
    end

    btn.MouseButton1Click:Connect(function()
        kbKey.Text = "..."
        kbKey.BackgroundColor3 = Color3.fromRGB(200, 140, 0)
        PENDING_BIND = {
            setDisplay = function(keyName)
                setDisplay(keyName)
            end,
            callback = onCapture,
        }
    end)

    return holder, setDisplay
end

-- ============================================================
--  MOUSE SIDE BUTTON DETECTION
-- ============================================================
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

-- ============================================================
--  BUILD UI SECTIONS
-- ============================================================
makeSection("Combat — Aimbot")
makeToggle("Aimbot",            CONFIG.AimbotEnabled,   function(v) CONFIG.AimbotEnabled   = v end)
makeDropdown("Aimbot Mode",     {"hold", "toggle"},     CONFIG.AimbotMode,     function(v) CONFIG.AimbotMode     = v end)
makeDropdown("Target Bone",     {"Head","Neck","Chest","Nearest","Priority"}, CONFIG.AimbotTarget, function(v) CONFIG.AimbotTarget = v end)
makeDropdown("FOV Shape",       {"circle","box"},       CONFIG.AimbotFOVShape, function(v) CONFIG.AimbotFOVShape = v end)
makeSlider  ("FOV Radius",      30, 900,                CONFIG.AimbotFOV,      0, function(v) CONFIG.AimbotFOV = v end)
makeSlider  ("Smooth",          0.01, 1.0,              CONFIG.AimbotSmooth,   2, function(v) CONFIG.AimbotSmooth = v end)
makeSlider  ("Power",           0.1, 3.0,               CONFIG.AimbotPower,    2, function(v) CONFIG.AimbotPower = v end)
makeSlider  ("Prediction",      0, 2,                   CONFIG.AimbotPredFactor, 2, function(v) CONFIG.AimbotPredFactor = v end)
makeSlider  ("Max Distance",    100, 5000,              CONFIG.AimbotMaxDist,  0, function(v) CONFIG.AimbotMaxDist = v end)
makeSlider  ("RCS Factor",      0, 1,                   CONFIG.AimbotRCSFactor, 2, function(v) CONFIG.AimbotRCSFactor = v end)
makeSlider  ("Jitter Amount",   0, 2,                   CONFIG.AimbotRandomizeAmt, 2, function(v) CONFIG.AimbotRandomizeAmt = v end)
makeToggle  ("Prediction",      CONFIG.AimbotPrediction, function(v) CONFIG.AimbotPrediction = v end)
makeToggle  ("Gravity Comp",    CONFIG.AimbotGravity,    function(v) CONFIG.AimbotGravity    = v end)
makeToggle  ("Team Check",      CONFIG.AimbotTeamCheck,  function(v) CONFIG.AimbotTeamCheck  = v end)
makeToggle  ("Wall Check",      CONFIG.AimbotWallCheck,  function(v) CONFIG.AimbotWallCheck  = v end)
makeToggle  ("RCS",             CONFIG.AimbotRCS,        function(v) CONFIG.AimbotRCS        = v end)
makeToggle  ("Humanize Jitter", CONFIG.AimbotRandomize,  function(v) CONFIG.AimbotRandomize  = v end)
makeToggle  ("Silent Aim",      CONFIG.AimbotSilent,     function(v) CONFIG.AimbotSilent     = v end)

makeSection("Binds")
makeBindRow("Aimbot Bind",
    function()
        if CONFIG.AimbotBindType == "mouse4" then return "Mouse4" end
        if CONFIG.AimbotBindType == "mouse5" then return "Mouse5" end
        return CONFIG.AimbotKey.Name
    end,
    function(keyName, typ)
        if typ == "key" then
            CONFIG.AimbotBindType = "key"
            local ok, kc = pcall(function() return Enum.KeyCode[keyName] end)
            if ok and kc then CONFIG.AimbotKey = kc end
        else
            CONFIG.AimbotBindType = typ
        end
    end
)

makeSection("Visuals — ESP")
makeToggle("ESP",             CONFIG.ESPEnabled,   function(v) CONFIG.ESPEnabled   = v end)
makeToggle("Box",             CONFIG.ESPBox,       function(v) CONFIG.ESPBox       = v end)
makeToggle("Name",            CONFIG.ESPName,      function(v) CONFIG.ESPName      = v end)
makeToggle("Health",          CONFIG.ESPHealth,    function(v) CONFIG.ESPHealth    = v end)
makeToggle("Distance",        CONFIG.ESPDistance,  function(v) CONFIG.ESPDistance  = v end)
makeToggle("Tracer",          CONFIG.ESPTracer,    function(v) CONFIG.ESPTracer    = v end)
makeToggle("Skeleton",        CONFIG.ESPSkeleton,  function(v) CONFIG.ESPSkeleton  = v end)
makeToggle("Team Color",      CONFIG.ESPTeamColor, function(v) CONFIG.ESPTeamColor = v end)
makeSlider ("Box Thickness",  0.5, 5,              CONFIG.ESPBoxThickness, 1, function(v) CONFIG.ESPBoxThickness = v end)
makeSlider ("Skeleton Thick", 0.5, 5,              CONFIG.ESPSkeletonThick, 1, function(v) CONFIG.ESPSkeletonThick = v end)
makeColorPicker("Enemy Color", CONFIG.ESPEnemyColor, function(c) CONFIG.ESPEnemyColor = c end)
makeColorPicker("Team Color",  CONFIG.ESPTeamCol,    function(c) CONFIG.ESPTeamCol = c end)

makeSection("FOV Circle")
makeToggle("FOV Circle",       CONFIG.FOVCircle,     function(v) CONFIG.FOVCircle     = v end)
makeToggle("FOV Filled",       CONFIG.FOVFilled,     function(v) CONFIG.FOVFilled     = v end)
makeSlider("FOV Thickness",    0.5, 5,               CONFIG.FOVThickness, 1, function(v) CONFIG.FOVThickness = v end)
makeColorPicker("FOV Color",   CONFIG.FOVColor,      function(c) CONFIG.FOVColor = c end)

makeSection("Movement")
makeToggle("Speed Hack",       CONFIG.SpeedEnabled,  function(v) CONFIG.SpeedEnabled = v end)
makeSlider("Speed Value",      16, 200,              CONFIG.SpeedValue, 0, function(v) CONFIG.SpeedValue = v end)
makeToggle("Jump Hack",        CONFIG.JumpEnabled,   function(v) CONFIG.JumpEnabled = v end)
makeSlider("Jump Power",       50, 500,              CONFIG.JumpValue, 0, function(v) CONFIG.JumpValue = v end)

makeSection("Menu Theme")
makeColorPicker("Accent",       CONFIG.Accent,       function(c) applyTheme("Accent", c) end)
makeColorPicker("Panel",        CONFIG.AccentPanel,  function(c) applyTheme("AccentPanel", c) end)
makeColorPicker("Sidebar",      CONFIG.AccentSide,   function(c) applyTheme("AccentSide", c) end)
makeColorPicker("Background",   CONFIG.AccentDark,   function(c) applyTheme("AccentDark", c) end)

onTheme("AccentDark",  function(c) main.BackgroundColor3 = c end)
onTheme("AccentSide",  function(c) sidebar.BackgroundColor3 = c end)
onTheme("Accent",      function(c) mainStroke.Color = c; logo.TextColor3 = c; content.ScrollBarImageColor3 = c end)

-- ============================================================
--  DRAWING OBJECTS
-- ============================================================
local fovCircle
local fovBox
if HAS_DRAWING then
    fovCircle = Drawing.new("Circle")
    fovCircle.Thickness = CONFIG.FOVThickness
    fovCircle.NumSides = 64
    fovCircle.Transparency = 1
    fovCircle.Filled = false

    fovBox = Drawing.new("Square")
    fovBox.Thickness = CONFIG.FOVThickness
    fovBox.Filled = false
    fovBox.Visible = false
end

local espCache = {}

local SKELETON_BONES = {
    {"Head", "UpperTorso"},
    {"UpperTorso", "LowerTorso"},
    {"UpperTorso", "LeftUpperArm"},
    {"LeftUpperArm", "LeftLowerArm"},
    {"LeftLowerArm", "LeftHand"},
    {"UpperTorso", "RightUpperArm"},
    {"RightUpperArm", "RightLowerArm"},
    {"RightLowerArm", "RightHand"},
    {"LowerTorso", "LeftUpperLeg"},
    {"LeftUpperLeg", "LeftLowerLeg"},
    {"LeftLowerLeg", "LeftFoot"},
    {"LowerTorso", "RightUpperLeg"},
    {"RightUpperLeg", "RightLowerLeg"},
    {"RightLowerLeg", "RightFoot"},
}

local function createESP()
    if not HAS_DRAWING then return nil end
    local e = {
        box = Drawing.new("Square"),
        name = Drawing.new("Text"),
        hp = Drawing.new("Text"),
        dist = Drawing.new("Text"),
        tracer = Drawing.new("Line"),
        bones = {},
    }
    e.box.Thickness = CONFIG.ESPBoxThickness
    e.box.Filled = false
    e.box.Visible = false

    e.name.Size = 13
    e.name.Center = true
    e.name.Outline = true
    e.name.Visible = false

    e.hp.Size = 12
    e.hp.Outline = true
    e.hp.Visible = false

    e.dist.Size = 11
    e.dist.Outline = true
    e.dist.Visible = false

    e.tracer.Thickness = 1.5
    e.tracer.Visible = false

    for i = 1, #SKELETON_BONES do
        local line = Drawing.new("Line")
        line.Thickness = CONFIG.ESPSkeletonThick
        line.Visible = false
        e.bones[i] = line
    end

    return e
end

local function hideESP(e)
    if not e then return end
    for k, obj in pairs(e) do
        if k == "bones" then
            for _, b in pairs(obj) do b.Visible = false end
        else
            obj.Visible = false
        end
    end
end

local function removeESP(player)
    local e = espCache[player]
    if not e then return end
    for k, obj in pairs(e) do
        if k == "bones" then
            for _, b in pairs(obj) do
                if b and b.Remove then b:Remove() end
            end
        elseif obj and obj.Remove then
            obj:Remove()
        end
    end
    espCache[player] = nil
end

local function getSkeletonPoints(char)
    local pts = {}
    local names = {
        "Head","UpperTorso","LowerTorso",
        "LeftUpperArm","LeftLowerArm","LeftHand",
        "RightUpperArm","RightLowerArm","RightHand",
        "LeftUpperLeg","LeftLowerLeg","LeftFoot",
        "RightUpperLeg","RightLowerLeg","RightFoot"
    }
    for _, name in ipairs(names) do
        local p = char:FindFirstChild(name)
        if p then pts[name] = p end
    end
    return pts
end

local lastESP = false

local function updateESP()
    if not CONFIG.ESPEnabled then
        if lastESP then
            for _, e in pairs(espCache) do hideESP(e) end
            lastESP = false
        end
        return
    end
    lastESP = true

    if not HAS_DRAWING then return end

    local vp = Camera.ViewportSize
    local myChar = LP.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local vpCenter = Vector2.new(vp.X / 2, vp.Y / 2)

    for _, plr in Players:GetPlayers() do
        if plr ~= LP then
            local char = plr.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local hum  = char and char:FindFirstChild("Humanoid")
            local e    = espCache[plr]

            if not (char and root and hum and hum.Health > 0) then
                if e then hideESP(e) end
            else
                if not e then
                    e = createESP()
                    if e then espCache[plr] = e end
                end

                if e then
                    local pos, onScreen = Camera:WorldToViewportPoint(root.Position)

                    if not onScreen then
                        hideESP(e)
                    else
                        local distance = myRoot and (root.Position - myRoot.Position).Magnitude or 0
                        local scale = math.clamp(1500 / math.max(distance, 1), 20, 320)
                        local w, h = scale * 0.55, scale * 1.1

                        local color = CONFIG.ESPEnemyColor
                        local isTeam = CONFIG.AimbotTeamCheck and plr.Team and LP.Team and plr.Team == LP.Team
                        if isTeam and CONFIG.ESPTeamColor then
                            color = CONFIG.ESPTeamCol
                        end

                        e.box.Thickness = CONFIG.ESPBoxThickness
                        e.box.Color = color
                        e.box.Size = Vector2.new(w, h)
                        e.box.Position = Vector2.new(pos.X - w / 2, pos.Y - h / 2)
                        e.box.Visible = CONFIG.ESPBox

                        e.name.Text = plr.Name
                        e.name.Position = Vector2.new(pos.X, pos.Y - h / 2 - 16)
                        e.name.Color = color
                        e.name.Visible = CONFIG.ESPName

                        e.hp.Text = string.format("%d HP", math.floor(hum.Health))
                        e.hp.Position = Vector2.new(pos.X + w / 2 + 4, pos.Y - 6)
                        e.hp.Color = Color3.fromRGB(255, 255, 255)
                        e.hp.Visible = CONFIG.ESPHealth

                        e.dist.Text = string.format("%dm", math.floor(distance))
                        e.dist.Position = Vector2.new(pos.X, pos.Y + h / 2 + 2)
                        e.dist.Color = Color3.fromRGB(200, 200, 200)
                        e.dist.Visible = CONFIG.ESPDistance

                        e.tracer.From = Vector2.new(vpCenter.X, 0)
                        e.tracer.To = Vector2.new(pos.X, pos.Y)
                        e.tracer.Color = color
                        e.tracer.Visible = CONFIG.ESPTracer

                        if CONFIG.ESPSkeleton then
                            local pts = getSkeletonPoints(char)
                            for i, bone in ipairs(SKELETON_BONES) do
                                local a, b = pts[bone[1]], pts[bone[2]]
                                local line = e.bones[i]
                                if a and b then
                                    local pa, oa = Camera:WorldToViewportPoint(a.Position)
                                    local pb, ob = Camera:WorldToViewportPoint(b.Position)
                                    if oa and ob then
                                        line.From = Vector2.new(pa.X, pa.Y)
                                        line.To = Vector2.new(pb.X, pb.Y)
                                        line.Color = color
                                        line.Thickness = CONFIG.ESPSkeletonThick
                                        line.Visible = true
                                    else
                                        line.Visible = false
                                    end
                                else
                                    line.Visible = false
                                end
                            end
                        else
                            for _, b in pairs(e.bones) do b.Visible = false end
                        end
                    end
                end
            end
        end
    end
end

-- ============================================================
--  AIMBOT
-- ============================================================
local aimbotActive = false
local toggleState = false
local rcsAccum = Vector2.new(0, 0)
local rcsLastLook = nil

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

local function getBonePosition(char, overrideTarget)
    local t = overrideTarget or CONFIG.AimbotTarget
    if t == "Head" then
        local p = char:FindFirstChild("Head")
        return p and p.Position
    elseif t == "Neck" then
        local p = char:FindFirstChild("Head") or char:FindFirstChild("UpperTorso")
        return p and p.Position
    elseif t == "Chest" then
        local p = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
        return p and p.Position
    else
        local p = char:FindFirstChild("Head") or char:FindFirstChild("UpperTorso")
        return p and p.Position
    end
end

local function isTeamMate(plr)
    return CONFIG.AimbotTeamCheck and plr.Team and LP.Team and plr.Team == LP.Team
end

local function getTarget()
    local best, bestScore = nil, math.huge
    local vpCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local fov = CONFIG.AimbotFOV / 2
    local myChar = LP.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local mode = CONFIG.AimbotTarget

    for _, plr in Players:GetPlayers() do
        if plr ~= LP and not isTeamMate(plr) then
            local char = plr.Character
            local hum  = char and char:FindFirstChild("Humanoid")
            if char and hum and hum.Health > 0 then
                local bonePos = getBonePosition(char)
                if bonePos then
                    local tooFar = false
                    if myRoot then
                        local dist3D = (bonePos - myRoot.Position).Magnitude
                        if dist3D > CONFIG.AimbotMaxDist then tooFar = true end
                    end

                    if not tooFar then
                        local screenPos, onScreen = Camera:WorldToViewportPoint(bonePos)
                        if onScreen then
                            local fovDist = (Vector2.new(screenPos.X, screenPos.Y) - vpCenter).Magnitude
                            local inFov = fovDist <= fov

                            if inFov and (not CONFIG.AimbotWallCheck or hasLineOfSight(char)) then
                                local score = fovDist
                                if mode == "Nearest" and myRoot then
                                    score = (bonePos - myRoot.Position).Magnitude
                                elseif mode == "Priority" then
                                    -- lowest health weighted
                                    score = fovDist * (hum.Health / hum.MaxHealth)
                                end
                                if score < bestScore then
                                    best, bestScore = char, score
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return best
end

local function isAimbotBindPressed()
    if CONFIG.AimbotBindType == "mouse4" then
        return isMouseSidePressed(4)
    elseif CONFIG.AimbotBindType == "mouse5" then
        return isMouseSidePressed(5)
    end
    return UserInput:IsKeyDown(CONFIG.AimbotKey)
end

local function applyAimbot(dt)
    if not (CONFIG.AimbotEnabled and aimbotActive) then
        rcsAccum = Vector2.new(0, 0)
        rcsLastLook = Camera.CFrame.LookVector
        return
    end

    local char = getTarget()
    if not char then
        rcsAccum = Vector2.new(0, 0)
        return
    end

    local bonePos = getBonePosition(char)
    if not bonePos then return end

    local targetPos = bonePos

    if CONFIG.AimbotPrediction then
        local bone = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
        local vel = bone and bone.AssemblyLinearVelocity or Vector3.zero
        local mag = vel.Magnitude
        if mag > 200 then vel = vel.Unit * 200 end
        targetPos = targetPos + vel * dt * CONFIG.AimbotPredFactor
    end

    if CONFIG.AimbotGravity then
        -- simple gravity drop compensation
        local origin = Camera.CFrame.Position
        local dist = (targetPos - origin).Magnitude
        local t = dist / 400
        targetPos = targetPos + Vector3.new(0, 0.5 * 196.2 * t * t * 0.5, 0)
    end

    if CONFIG.AimbotRandomize and CONFIG.AimbotRandomizeAmt > 0 then
        local j = CONFIG.AimbotRandomizeAmt
        targetPos = targetPos + Vector3.new(
            (math.random() - 0.5) * j,
            (math.random() - 0.5) * j,
            (math.random() - 0.5) * j
        )
    end

    local desired = CFrame.new(Camera.CFrame.Position, targetPos)

    if CONFIG.AimbotRCS then
        if rcsLastLook then
            local curLook = Camera.CFrame.LookVector
            local recoilDelta = Vector2.new(
                (curLook.X - rcsLastLook.X),
                (curLook.Y - rcsLastLook.Y)
            )
            rcsAccum = rcsAccum:Lerp(recoilDelta * CONFIG.AimbotRCSFactor * 10, 0.2)
        end
        rcsLastLook = Camera.CFrame.LookVector
    else
        rcsAccum = rcsAccum:Lerp(Vector2.zero, 0.2)
    end

    local power = math.clamp(CONFIG.AimbotPower, 0.1, 3.0)
    local smoothBase = math.clamp(CONFIG.AimbotSmooth, 0.01, 1.0)
    local alpha = math.clamp(1 - math.exp(-smoothBase * 60 * power * dt), 0, 1)

    if CONFIG.AimbotSilent then
        -- mouse-move style (best-effort; depends on executor)
        local relX = desired.LookVector.X - Camera.CFrame.LookVector.X
        local relY = desired.LookVector.Y - Camera.CFrame.LookVector.Y
        local ok, mousemoverel = pcall(function()
            local env2 = (getfenv and getfenv()) or _G
            return env2.mousemoverel
        end)
        if ok and type(mousemoverel) == "function" then
            pcall(mousemoverel, relX * alpha * 400, relY * alpha * 400)
        else
            Camera.CFrame = Camera.CFrame:Lerp(desired, alpha)
        end
    else
        Camera.CFrame = Camera.CFrame:Lerp(desired, alpha)
    end
end

-- ============================================================
--  INPUT
-- ============================================================
UserInput.InputBegan:Connect(function(input, processed)
    if processed then return end

    -- bind capture (highest priority)
    if PENDING_BIND then
        if input.UserInputType == Enum.UserInputType.Keyboard then
            PENDING_BIND.callback(input.KeyCode.Name, "key")
            PENDING_BIND.setDisplay(input.KeyCode.Name)
            PENDING_BIND = nil
            return
        end
    end

    if input.KeyCode == CONFIG.MenuKey then
        CONFIG.MenuVisible = not CONFIG.MenuVisible
        main.Visible = CONFIG.MenuVisible
    end

    if CONFIG.AimbotEnabled and CONFIG.AimbotMode == "toggle" then
        local isBind = false
        if CONFIG.AimbotBindType == "key" and input.KeyCode == CONFIG.AimbotKey then
            isBind = true
        end
        if isBind then
            toggleState = not toggleState
        end
    end
end)

-- mouse-side capture inside bind
RunService.RenderStepped:Connect(function()
    if PENDING_BIND then
        if isMouseSidePressed(4) then
            PENDING_BIND.callback("Mouse4", "mouse4")
            PENDING_BIND.setDisplay("Mouse4")
            PENDING_BIND = nil
        elseif isMouseSidePressed(5) then
            PENDING_BIND.callback("Mouse5", "mouse5")
            PENDING_BIND.setDisplay("Mouse5")
            PENDING_BIND = nil
        end
    end
end)

-- ============================================================
--  MOVEMENT
-- ============================================================
local speedWasEnabled = false
local originalSpeed = 16
local jumpWasEnabled = false
local originalJump = 50

RunService.Heartbeat:Connect(function()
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

    if CONFIG.JumpEnabled then
        if not jumpWasEnabled then
            originalJump = hum.JumpPower
            jumpWasEnabled = true
        end
        hum.JumpPower = CONFIG.JumpValue
        hum.UseJumpPower = true
    elseif jumpWasEnabled then
        hum.JumpPower = originalJump
        jumpWasEnabled = false
    end
end)

-- ============================================================
--  MAIN LOOP
-- ============================================================
local espAccum = 0
local ESP_INTERVAL = 1 / 30

RunService.RenderStepped:Connect(function(dt)
    Camera = workspace.CurrentCamera

    if CONFIG.AimbotEnabled then
        if CONFIG.AimbotMode == "toggle" then
            aimbotActive = toggleState
        else
            aimbotActive = isAimbotBindPressed()
        end
    else
        aimbotActive = false
    end

    applyAimbot(dt)

    espAccum = espAccum + dt
    if espAccum >= ESP_INTERVAL then
        espAccum = 0

        local vp = Camera.ViewportSize
        local center = Vector2.new(vp.X / 2, vp.Y / 2)
        local fovOn = CONFIG.FOVCircle and CONFIG.AimbotEnabled

        if fovCircle then
            fovCircle.Visible = fovOn and CONFIG.AimbotFOVShape == "circle"
            fovCircle.Position = center
            fovCircle.Radius = CONFIG.AimbotFOV / 2
            fovCircle.Color = CONFIG.FOVColor
            fovCircle.Thickness = CONFIG.FOVThickness
            fovCircle.Filled = CONFIG.FOVFilled
        end
        if fovBox then
            fovBox.Visible = fovOn and CONFIG.AimbotFOVShape == "box"
            local size = CONFIG.AimbotFOV
            fovBox.Size = Vector2.new(size, size)
            fovBox.Position = Vector2.new(center.X - size / 2, center.Y - size / 2)
            fovBox.Color = CONFIG.FOVColor
            fovBox.Thickness = CONFIG.FOVThickness
            fovBox.Filled = CONFIG.FOVFilled
        end

        updateESP()
    end
end)

Players.PlayerRemoving:Connect(removeESP)

print("[FC Menu] v4.0 carregado. Aimbot ULTRA. Tudo configurável.")

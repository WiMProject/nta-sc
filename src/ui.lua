--[[
  NTA / ui.lua — Premium interface
  Glassmorphism, gradient accent, animasi, stat cards, tab slider.
]]

local TweenService = game:GetService("TweenService")

local C = {
    BG       = Color3.fromRGB(12, 14, 23),
    Glass    = Color3.fromRGB(22, 26, 42),
    Card     = Color3.fromRGB(30, 35, 55),
    CardHi   = Color3.fromRGB(40, 47, 72),
    Stroke   = Color3.fromRGB(55, 75, 120),
    Cyan     = Color3.fromRGB(70, 200, 255),
    Violet   = Color3.fromRGB(155, 105, 255),
    Green    = Color3.fromRGB(60, 200, 125),
    Red      = Color3.fromRGB(225, 75, 90),
    Amber    = Color3.fromRGB(245, 165, 65),
    Text     = Color3.fromRGB(240, 244, 255),
    Muted    = Color3.fromRGB(145, 160, 195),
    Dim      = Color3.fromRGB(95, 108, 140),
    LogBg    = Color3.fromRGB(8, 10, 17)
}

local TWEEN = TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

local Gui = Instance.new("ScreenGui", PG)
Gui.Name = "NTA_Ultimate"
Gui.DisplayOrder = 999
Gui.ResetOnSpawn = false

-- shadow layer
local Shadow = Instance.new("ImageLabel", Gui)
Shadow.Size = UDim2.new(0, 412, 0, 632)
Shadow.Position = UDim2.new(0, 26, 0, 96)
Shadow.BackgroundTransparency = 1
Shadow.Image = "rbxassetid://6014261993"
Shadow.ImageColor3 = Color3.new(0, 0, 0)
Shadow.ImageTransparency = 0.5
Shadow.ScaleType = Enum.ScaleType.Slice
Shadow.SliceCenter = Rect.new(49, 49, 450, 450)
Shadow.ZIndex = 19

local Main = Instance.new("Frame", Gui)
Main.Size = UDim2.new(0, 400, 0, 620)
Main.Position = UDim2.new(0, 20, 0, 80)
Main.BackgroundColor3 = C.BG
Main.Active = true
Main.Draggable = true
Main.ZIndex = 20
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 18)
local outline = Instance.new("UIStroke", Main)
outline.Color = C.Stroke
outline.Thickness = 1.2
outline.Transparency = 0.35

-- ================= HEADER =================
local Header = Instance.new("Frame", Main)
Header.Size = UDim2.new(1, 0, 0, 66)
Header.BackgroundColor3 = C.Glass
Header.ZIndex = 21
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 18)
local hmask = Instance.new("Frame", Header)
hmask.Size = UDim2.new(1, 0, 0, 18)
hmask.Position = UDim2.new(0, 0, 1, -18)
hmask.BackgroundColor3 = C.Glass
hmask.ZIndex = 21
hmask.Parent = Header

local glowBar = Instance.new("Frame", Header)
glowBar.Size = UDim2.new(0, 3, 0, 30)
glowBar.Position = UDim2.new(0, 14, 0, 18)
glowBar.BackgroundColor3 = C.Cyan
glowBar.ZIndex = 22
Instance.new("UICorner", glowBar).CornerRadius = UDim.new(0, 2)
glowBar.Parent = Header

-- logo mark
local logo = Instance.new("Frame", Header)
logo.Size = UDim2.new(0, 34, 0, 34)
logo.Position = UDim2.new(0, 26, 0, 16)
logo.BackgroundColor3 = C.Violet
logo.ZIndex = 22
Instance.new("UICorner", logo).CornerRadius = UDim.new(0, 10)
logo.Parent = Header
local logoMark = Instance.new("TextLabel", logo)
logoMark.Size = UDim2.new(1, 0, 1, 0)
logoMark.BackgroundTransparency = 1
logoMark.Text = "✦"
logoMark.TextColor3 = Color3.new(1, 1, 1)
logoMark.Font = Enum.Font.GothamBold
logoMark.TextSize = 18
logoMark.ZIndex = 23
logoMark.Parent = logo

local title = Instance.new("TextLabel", Header)
title.Size = UDim2.new(1, -150, 0, 20)
title.Position = UDim2.new(0, 70, 0, 16)
title.BackgroundTransparency = 1
title.Text = "NAME THEM ALL"
title.TextColor3 = C.Text
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.ZIndex = 22
title.Parent = Header

local subtitle = Instance.new("TextLabel", Header)
subtitle.Size = UDim2.new(1, -150, 0, 16)
subtitle.Position = UDim2.new(0, 70, 0, 37)
subtitle.BackgroundTransparency = 1
subtitle.Text = "ULTIMATE  •  " .. #KEYS .. " categories  •  3.6k answers"
subtitle.TextColor3 = C.Muted
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 10
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.ZIndex = 22
subtitle.Parent = Header

local function headerBtn(text, x, color)
    local b = Instance.new("TextButton", Header)
    b.Size = UDim2.new(0, 28, 0, 28)
    b.Position = UDim2.new(1, x, 0, 19)
    b.BackgroundColor3 = color
    b.Text = text
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.ZIndex = 22
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.Parent = Header
    return b
end

local minBtn = headerBtn("-", -74, C.CardHi)
local closeBtn = headerBtn("×", -38, C.Red)

-- ================= TABS =================
local TabBar = Instance.new("Frame", Main)
TabBar.Size = UDim2.new(1, -24, 0, 34)
TabBar.Position = UDim2.new(0, 12, 0, 74)
TabBar.BackgroundColor3 = C.Glass
TabBar.ZIndex = 21
Instance.new("UICorner", TabBar).CornerRadius = UDim.new(0, 9)
TabBar.Parent = Main

local indicator = Instance.new("Frame", TabBar)
indicator.Size = UDim2.new(0.5, -6, 1, -6)
indicator.Position = UDim2.new(0, 3, 0, 3)
indicator.BackgroundColor3 = C.Violet
indicator.ZIndex = 22
Instance.new("UICorner", indicator).CornerRadius = UDim.new(0, 7)
indicator.Parent = TabBar

local tabLabels = {}
for i, name in ipairs({ "MAIN", "CATEGORIES" }) do
    local l = Instance.new("TextButton", TabBar)
    l.Size = UDim2.new(0.5, -4, 1, -4)
    l.Position = UDim2.new((i - 1) * 0.5 + 0.005, 0, 0, 2)
    l.BackgroundTransparency = 1
    l.Text = name
    l.TextColor3 = i == 1 and Color3.new(1, 1, 1) or C.Muted
    l.Font = Enum.Font.GothamBold
    l.TextSize = 10
    l.ZIndex = 23
    l.Parent = TabBar
    tabLabels[i] = l
end

-- ================= PAGES =================
local PageMain = Instance.new("Frame", Main)
PageMain.Size = UDim2.new(1, -24, 1, -120)
PageMain.Position = UDim2.new(0, 12, 0, 116)
PageMain.BackgroundTransparency = 1
PageMain.ZIndex = 21
PageMain.Parent = Main

local PageCats = Instance.new("Frame", Main)
PageCats.Size = PageMain.Size
PageCats.Position = PageMain.Position
PageCats.BackgroundTransparency = 1
PageCats.ZIndex = 21
PageCats.Visible = false
PageCats.Parent = Main

-- ================= HELPERS =================
local function card(parent, y, h, color)
    local f = Instance.new("Frame", parent)
    f.Size = UDim2.new(1, 0, 0, h)
    f.Position = UDim2.new(0, 0, 0, y)
    f.BackgroundColor3 = color or C.Card
    f.ZIndex = 22
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 12)
    local s = Instance.new("UIStroke", f)
    s.Color = C.Stroke
    s.Thickness = 1
    s.Transparency = 0.6
    f.Parent = parent
    return f
end

local function label(parent, text, x, y, w, h, size, color, font, align)
    local l = Instance.new("TextLabel", parent)
    l.Size = UDim2.new(w, 0, 0, h)
    l.Position = UDim2.new(x, 0, 0, y)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = color or C.Text
    l.Font = font or Enum.Font.Gotham
    l.TextSize = size or 11
    l.TextXAlignment = align or Enum.TextXAlignment.Left
    l.ZIndex = 23
    l.Parent = parent
    return l
end

local function actionBtn(parent, glyph, text, y, x, color)
    local b = Instance.new("TextButton", parent)
    b.Size = UDim2.new(0.5, -5, 0, 36)
    b.Position = UDim2.new(x, x > 0 and 5 or 0, 0, y)
    b.BackgroundColor3 = color
    b.Text = glyph .. "   " .. text
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.ZIndex = 23
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 9)
    local st = Instance.new("UIStroke", b)
    st.Color = Color3.new(1, 1, 1)
    st.Transparency = 0.85
    st.Thickness = 1
    b.Parent = parent
    b.MouseEnter:Connect(function()
        local hover = color:Lerp(Color3.new(1, 1, 1), 0.10)
        TweenService:Create(b, TWEEN, { BackgroundColor3 = hover }):Play()
        TweenService:Create(b, TWEEN, { Size = UDim2.new(0.5, -3, 0, 38) }):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b, TWEEN, { BackgroundColor3 = color }):Play()
        TweenService:Create(b, TWEEN, { Size = UDim2.new(0.5, -5, 0, 36) }):Play()
    end)
    return b
end

-- ================= STATUS CARD =================
local hero = card(PageMain, 0, 78, C.Glass)
local heroIcon = label(hero, "◈", 0.035, 20, 0.1, 34, 24, C.Cyan, Enum.Font.GothamBold)
local heroTitle = label(hero, "STANDBY", 0.15, 14, 0.8, 22, 14, C.Text, Enum.Font.GothamBold)
local heroSub = label(hero, "Pilih kategori lalu nyalakan AUTO", 0.15, 38, 0.82, 18, 10, C.Muted)
local heroPct = label(hero, "0%", 0.85, 16, 0.12, 18, 11, C.Cyan, Enum.Font.GothamBold, Enum.TextXAlignment.Right)

local barTrack = Instance.new("Frame", hero)
barTrack.Size = UDim2.new(0.92, 0, 0, 6)
barTrack.Position = UDim2.new(0.04, 0, 0, 62)
barTrack.BackgroundColor3 = Color3.fromRGB(35, 40, 62)
barTrack.ZIndex = 23
Instance.new("UICorner", barTrack).CornerRadius = UDim.new(0, 3)
barTrack.Parent = hero

local barGlow = Instance.new("Frame", barTrack)
barGlow.Size = UDim2.new(0, 0, 1, 0)
barGlow.BackgroundColor3 = C.Cyan
barGlow.BackgroundTransparency = 0.35
barGlow.ZIndex = 24
Instance.new("UICorner", barGlow).CornerRadius = UDim.new(0, 3)
barGlow.Parent = barTrack

local barFill = Instance.new("Frame", barTrack)
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = C.Green
barFill.ZIndex = 25
Instance.new("UICorner", barFill).CornerRadius = UDim.new(0, 3)
barFill.Parent = barTrack

-- ================= STAT CARDS =================
local statRow = Instance.new("Frame", PageMain)
statRow.Size = UDim2.new(1, 0, 0, 52)
statRow.Position = UDim2.new(0, 0, 0, 86)
statRow.BackgroundTransparency = 1
statRow.ZIndex = 22
statRow.Parent = PageMain

local function statCard(i, value, name, color)
    local f = card(statRow, 0, 52, C.Card)
    f.Size = UDim2.new(0.32, -4, 0, 52)
    f.Position = UDim2.new((i - 1) * 0.34, 0, 0, 0)
    f.Parent = statRow
    local valueLbl = label(f, value, 0.1, 9, 0.85, 20, 15, color, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
    label(f, name, 0.05, 32, 0.9, 14, 8, C.Muted, Enum.Font.Gotham, Enum.TextXAlignment.Center)
    return f, valueLbl
end

local statCats, statCatsVal = statCard(1, tostring(#KEYS), "CATEGORIES", C.Violet)
local statAns, statAnsVal = statCard(2, "0", "ANSWERS", C.Cyan)
local statDelay, statDelayVal = statCard(3, "0.10", "DELAY", C.Amber)

-- ================= TOGGLE =================
local toggleCard = card(PageMain, 146, 46, C.Card)
label(toggleCard, "AUTO SUBMIT", 0.04, 14, 0.7, 20, 11, C.Text, Enum.Font.GothamBold)
local toggleDesc = label(toggleCard, "Kirim otomatis saat round mulai", 0.04, 30, 0.72, 13, 8, C.Muted)

local track = Instance.new("TextButton", toggleCard)
track.Size = UDim2.new(0, 50, 0, 26)
track.Position = UDim2.new(1, -62, 0, 10)
track.BackgroundColor3 = C.Red
track.Text = ""
track.ZIndex = 23
Instance.new("UICorner", track).CornerRadius = UDim.new(0, 13)
track.Parent = toggleCard

local knob = Instance.new("Frame", track)
knob.Size = UDim2.new(0, 20, 0, 20)
knob.Position = UDim2.new(0, 3, 0, 3)
knob.BackgroundColor3 = Color3.new(1, 1, 1)
knob.ZIndex = 24
Instance.new("UICorner", knob).CornerRadius = UDim.new(0, 10)
knob.Parent = track

-- ================= ACTIONS =================
local bDetect = actionBtn(PageMain, "◎", "DETECT", 202, 0, C.Cyan)
local bStart = actionBtn(PageMain, "▶", "START", 202, 0.5, C.Green)
local bStop = actionBtn(PageMain, "■", "STOP", 246, 0, C.Red)
local bDelay = actionBtn(PageMain, "◷", "DELAY", 246, 0.5, C.Amber)
local bCopy = actionBtn(PageMain, "⧉", "COPY LOG", 290, 0, C.Violet)
local bInfo = actionBtn(PageMain, "ⓘ", "INFO", 290, 0.5, C.CardHi)

local toast = label(PageMain, "", 0, 334, 1, 18, 9, C.Cyan, Enum.Font.GothamBold, Enum.TextXAlignment.Center)

-- ================= LOG =================
local logCard = card(PageMain, 358, 122, C.LogBg)
local logHeader = label(logCard, "  LIVE LOG", 0, 6, 1, 16, 9, C.Dim, Enum.Font.GothamBold)
local logLine = Instance.new("Frame", logCard)
logLine.Size = UDim2.new(1, -16, 0, 1)
logLine.Position = UDim2.new(0, 8, 0, 24)
logLine.BackgroundColor3 = C.Stroke
logLine.BackgroundTransparency = 0.5
logLine.ZIndex = 23
logLine.Parent = logCard

local logLbl = Instance.new("TextLabel", logCard)
logLbl.Size = UDim2.new(1, -16, 0, 88)
logLbl.Position = UDim2.new(0, 8, 0, 30)
logLbl.BackgroundTransparency = 1
logLbl.TextColor3 = Color3.fromRGB(145, 225, 175)
logLbl.Font = Enum.Font.Gotham
logLbl.TextSize = 9
logLbl.TextWrapped = true
logLbl.TextYAlignment = Enum.TextYAlignment.Top
logLbl.ZIndex = 23
logLbl.Parent = logCard

-- footer
label(PageMain, "NTA ULTIMATE  •  v1.0  •  Flow-ready", 0, 488, 1, 14, 8, C.Dim, Enum.Font.Gotham, Enum.TextXAlignment.Center)

local nAnswers = 0
for _, v in pairs(DB) do nAnswers = nAnswers + #v end
statAnsVal.Text = tostring(nAnswers)

-- ================= CATEGORIES =================
local catsHead = label(PageCats, "PILIH KATEGORI", 0, 0, 0.7, 22, 11, C.Text, Enum.Font.GothamBold)
local catsCount = label(PageCats, #KEYS .. " available", 0.7, 2, 0.3, 18, 9, C.Muted, Enum.Font.Gotham, Enum.TextXAlignment.Right)

local Scroll = Instance.new("ScrollingFrame", PageCats)
Scroll.Size = UDim2.new(1, 0, 0, 460)
Scroll.Position = UDim2.new(0, 0, 0, 28)
Scroll.BackgroundColor3 = Color3.fromRGB(18, 21, 34)
Scroll.BorderSizePixel = 0
Scroll.ScrollBarThickness = 4
Scroll.ScrollBarImageColor3 = C.Violet
Scroll.ZIndex = 22
Instance.new("UICorner", Scroll).CornerRadius = UDim.new(0, 10)
local lay = Instance.new("UIListLayout", Scroll)
lay.Padding = UDim.new(0, 4)
lay.SortOrder = Enum.SortOrder.LayoutOrder
local pad = Instance.new("UIPadding", Scroll)
pad.PaddingTop = UDim.new(0, 6)
pad.PaddingLeft = UDim.new(0, 6)
pad.PaddingRight = UDim.new(0, 6)
Scroll.Parent = PageCats

local catBtns = {}
for i, k in ipairs(KEYS) do
    local b = Instance.new("TextButton", Scroll)
    b.Size = UDim2.new(1, -4, 0, 30)
    b.BackgroundColor3 = i % 2 == 0 and C.Card or C.CardHi
    b.Text = string.format("%02d", i) .. "   " .. k:gsub("_", " "):upper() .. "   ·   " .. #DB[k]
    b.TextColor3 = C.Text
    b.Font = Enum.Font.Gotham
    b.TextSize = 10
    b.LayoutOrder = i
    b.ZIndex = 23
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    b.MouseButton1Click:Connect(function()
        setCat(k)
        heroTitle.Text = k:upper()
        heroSub.Text = #DB[k] .. " jawaban siap dikirim"
        for _, o in pairs(catBtns) do o.BackgroundColor3 = C.Card end
        b.BackgroundColor3 = C.Green
        log("Selected: " .. k)
    end)
    catBtns[k] = b
    b.Parent = Scroll
end
lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    Scroll.CanvasSize = UDim2.new(0, 0, 0, lay.AbsoluteContentSize.Y + 10)
end)

-- ================= SINKS =================
local function flashToast(msg)
    toast.Text = msg
    toast.TextTransparency = 0
    TweenService:Create(toast, TweenInfo.new(0.6, Enum.EasingStyle.Quad), { TextTransparency = 1 }):Play()
end

setLogSink(function(msg, all)
    if logLbl and logLbl.Parent then logLbl.Text = table.concat(all, "\n") end
    flashToast(msg)
end)

setProgressSink(function(sent, total, cat)
    local pct = total > 0 and sent / total or 0
    heroTitle.Text = (cat or "-"):upper()
    heroSub.Text = sent .. " / " .. total .. " jawaban terkirim"
    heroPct.Text = math.floor(pct * 100) .. "%"
    TweenService:Create(barFill, TWEEN, { Size = UDim2.new(pct, 0, 1, 0) }):Play()
    TweenService:Create(barGlow, TweenInfo.new(0.3), { Size = UDim2.new(math.min(pct + 0.03, 1), 0, 1, 0) }):Play()
end)

local function updateToggle()
    local on = State.on
    TweenService:Create(track, TWEEN, { BackgroundColor3 = on and C.Green or C.Red }):Play()
    TweenService:Create(knob, TWEEN, { Position = on and UDim2.new(1, -23, 0, 3) or UDim2.new(0, 3, 0, 3) }):Play()
    toggleDesc.Text = on and "Aktif — menunggu round" or "Kirim otomatis saat round mulai"
end

-- ================= EVENTS =================
track.MouseButton1Click:Connect(function()
    State.on = not State.on
    updateToggle()
    log(State.on and "AUTO ON" or "AUTO OFF")
end)

bDetect.MouseButton1Click:Connect(function()
    local k = detect()
    if k then
        setCat(k)
        heroTitle.Text = k:upper()
        heroSub.Text = #DB[k] .. " jawaban siap dikirim"
        log("DETECT => " .. k)
    else
        log("Kategori belum terdeteksi")
    end
end)

bStart.MouseButton1Click:Connect(function()
    State.on = true
    updateToggle()
    run()
end)

bStop.MouseButton1Click:Connect(function()
    State.on = false
    State.running = false
    updateToggle()
    log("STOP")
end)

bDelay.MouseButton1Click:Connect(function()
    State.di = State.di % #DELAYS + 1
    State.delay = DELAYS[State.di]
    statDelayVal.Text = string.format("%.2f", State.delay)
    log("Delay " .. string.format("%.2f", State.delay) .. "s")
end)

bCopy.MouseButton1Click:Connect(function()
    pcall(function() setclipboard(table.concat(getLog(), "\n")) end)
    log("Log disalin ke clipboard")
end)

bInfo.MouseButton1Click:Connect(function()
    log(#KEYS .. " kategori · " .. nAnswers .. " jawaban · anti-dup ON")
end)

tabLabels[1].MouseButton1Click:Connect(function()
    PageMain.Visible = true
    PageCats.Visible = false
    TweenService:Create(indicator, TWEEN, { Position = UDim2.new(0, 3, 0, 3), BackgroundColor3 = C.Violet }):Play()
    tabLabels[1].TextColor3 = Color3.new(1, 1, 1)
    tabLabels[2].TextColor3 = C.Muted
end)

tabLabels[2].MouseButton1Click:Connect(function()
    PageMain.Visible = false
    PageCats.Visible = true
    TweenService:Create(indicator, TWEEN, { Position = UDim2.new(0.5, 3, 0, 3), BackgroundColor3 = C.Cyan }):Play()
    tabLabels[2].TextColor3 = Color3.new(1, 1, 1)
    tabLabels[1].TextColor3 = C.Muted
end)

minBtn.MouseButton1Click:Connect(function()
    if PageMain.Visible or PageCats.Visible then
        PageMain.Visible = false
        PageCats.Visible = false
        TabBar.Visible = false
        Main.Size = UDim2.new(0, 400, 0, 66)
        Shadow.Visible = false
        minBtn.Text = "+"
    else
        PageMain.Visible = true
        TabBar.Visible = true
        Main.Size = UDim2.new(0, 400, 0, 620)
        Shadow.Visible = true
        minBtn.Text = "-"
    end
end)

closeBtn.MouseButton1Click:Connect(function()
    State.on = false
    State.running = false
    if Gui.Parent then Gui:Destroy() end
    if Shadow.Parent then Shadow:Destroy() end
end)

-- auto-start
task.spawn(function()
    while Gui.Parent do
        task.wait(0.8)
        if Config.AutoStartOnRound and State.on and not State.running and not State.cat then
            local k = detect()
            if k then
                setCat(k)
                log("Round detected: " .. k)
                run()
            end
        end
    end
end)

-- entrance animation
Main.Size = UDim2.new(0, 360, 0, 30)
Main.BackgroundTransparency = 0.4
TweenService:Create(Main, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
    Size = UDim2.new(0, 400, 0, 620),
    BackgroundTransparency = 0
}):Play()

updateToggle()

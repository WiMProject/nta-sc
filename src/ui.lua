--[[
  NTA / ui.lua
  Interface modern: tab Main + Categories, toggle pill, progress bar, toast.
]]

local TweenService = game:GetService("TweenService")

local Theme = {
    BG        = Color3.fromRGB(13, 15, 24),
    Panel     = Color3.fromRGB(20, 23, 36),
    Card      = Color3.fromRGB(27, 31, 48),
    Accent    = Color3.fromRGB(75, 145, 255),
    Accent2   = Color3.fromRGB(130, 95, 255),
    Green     = Color3.fromRGB(45, 175, 105),
    Red       = Color3.fromRGB(200, 65, 75),
    Amber     = Color3.fromRGB(225, 150, 60),
    Text      = Color3.fromRGB(235, 240, 255),
    Muted     = Color3.fromRGB(145, 158, 185),
    LogBg     = Color3.fromRGB(8, 10, 17)
}

local Gui = Instance.new("ScreenGui", PG)
Gui.Name = "NTA_Ultimate"
Gui.DisplayOrder = 999
Gui.ResetOnSpawn = false

local Main = Instance.new("Frame", Gui)
Main.Size = UDim2.new(0, 380, 0, 580)
Main.Position = UDim2.new(0, 20, 0, 80)
Main.BackgroundColor3 = Theme.BG
Main.Active = true
Main.Draggable = true
Main.ZIndex = 20
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 16)
local outline = Instance.new("UIStroke", Main)
outline.Color = Color3.fromRGB(60, 90, 150)
outline.Thickness = 1.3

-- shadow
local shadow = Instance.new("ImageLabel", Gui)
shadow.Name = "Shadow"
shadow.Size = Main.Size + UDim2.new(0, 12, 0, 12)
shadow.Position = Main.Position + UDim2.new(0, 6, 0, 8)
shadow.BackgroundTransparency = 1
shadow.Image = "rbxassetid://6014261993"
shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
shadow.ImageTransparency = 0.55
shadow.ScaleType = Enum.ScaleType.Slice
shadow.SliceCenter = Rect.new(49, 49, 450, 450)
shadow.ZIndex = 19

-- ================= HEADER =================
local Header = Instance.new("Frame", Main)
Header.Size = UDim2.new(1, 0, 0, 58)
Header.BackgroundColor3 = Theme.Panel
Header.ZIndex = 21
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 16)
local hMask = Instance.new("Frame", Header)
hMask.Size = UDim2.new(1, 0, 0, 16)
hMask.Position = UDim2.new(0, 0, 1, -16)
hMask.BackgroundColor3 = Theme.Panel
hMask.ZIndex = 21
hMask.Parent = Header

local accentBar = Instance.new("Frame", Header)
accentBar.Size = UDim2.new(0, 4, 0, 30)
accentBar.Position = UDim2.new(0, 12, 0, 14)
accentBar.BackgroundColor3 = Theme.Accent
accentBar.ZIndex = 22
Instance.new("UICorner", accentBar).CornerRadius = UDim.new(0, 2)
accentBar.Parent = Header

local titleLbl = Instance.new("TextLabel", Header)
titleLbl.Size = UDim2.new(1, -110, 0, 24)
titleLbl.Position = UDim2.new(0, 24, 0, 12)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "NAME THEM ALL"
titleLbl.TextColor3 = Theme.Text
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 15
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.ZIndex = 22
titleLbl.Parent = Header

local subLbl = Instance.new("TextLabel", Header)
subLbl.Size = UDim2.new(1, -110, 0, 18)
subLbl.Position = UDim2.new(0, 24, 0, 34)
subLbl.BackgroundTransparency = 1
subLbl.Text = "ULTIMATE  •  " .. #KEYS .. " categories"
subLbl.TextColor3 = Theme.Muted
subLbl.Font = Enum.Font.Gotham
subLbl.TextSize = 10
subLbl.TextXAlignment = Enum.TextXAlignment.Left
subLbl.ZIndex = 22
subLbl.Parent = Header

local minBtn = Instance.new("TextButton", Header)
minBtn.Size = UDim2.new(0, 30, 0, 30)
minBtn.Position = UDim2.new(1, -74, 0, 14)
minBtn.BackgroundColor3 = Theme.Card
minBtn.Text = "-"
minBtn.TextColor3 = Theme.Text
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 15
minBtn.ZIndex = 22
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 8)
minBtn.Parent = Header

local unBtn = Instance.new("TextButton", Header)
unBtn.Size = UDim2.new(0, 30, 0, 30)
unBtn.Position = UDim2.new(1, -38, 0, 14)
unBtn.BackgroundColor3 = Theme.Red
unBtn.Text = "X"
unBtn.TextColor3 = Color3.new(1, 1, 1)
unBtn.Font = Enum.Font.GothamBold
unBtn.TextSize = 13
unBtn.ZIndex = 22
Instance.new("UICorner", unBtn).CornerRadius = UDim.new(0, 8)
unBtn.Parent = Header

-- ================= TABS =================
local TabBar = Instance.new("Frame", Main)
TabBar.Size = UDim2.new(1, -20, 0, 32)
TabBar.Position = UDim2.new(0, 10, 0, 64)
TabBar.BackgroundColor3 = Theme.Panel
TabBar.ZIndex = 21
Instance.new("UICorner", TabBar).CornerRadius = UDim.new(0, 8)
TabBar.Parent = Main

local tabMain = Instance.new("TextButton", TabBar)
tabMain.Size = UDim2.new(0.5, -4, 1, -4)
tabMain.Position = UDim2.new(0, 2, 0, 2)
tabMain.BackgroundColor3 = Theme.Accent
tabMain.Text = "MAIN"
tabMain.TextColor3 = Color3.new(1, 1, 1)
tabMain.Font = Enum.Font.GothamBold
tabMain.TextSize = 11
tabMain.ZIndex = 22
Instance.new("UICorner", tabMain).CornerRadius = UDim.new(0, 6)
tabMain.Parent = TabBar

local tabCats = Instance.new("TextButton", TabBar)
tabCats.Size = UDim2.new(0.5, -4, 1, -4)
tabCats.Position = UDim2.new(0.5, 2, 0, 2)
tabCats.BackgroundColor3 = Theme.Card
tabCats.Text = "CATEGORIES"
tabCats.TextColor3 = Theme.Muted
tabCats.Font = Enum.Font.GothamBold
tabCats.TextSize = 11
tabCats.ZIndex = 22
Instance.new("UICorner", tabCats).CornerRadius = UDim.new(0, 6)
tabCats.Parent = TabBar

-- ================= CONTAINERS =================
local MainPage = Instance.new("Frame", Main)
MainPage.Size = UDim2.new(1, -20, 1, -104)
MainPage.Position = UDim2.new(0, 10, 0, 102)
MainPage.BackgroundTransparency = 1
MainPage.ZIndex = 21
MainPage.Parent = Main

local CatsPage = Instance.new("Frame", Main)
CatsPage.Size = MainPage.Size
CatsPage.Position = MainPage.Position
CatsPage.BackgroundTransparency = 1
CatsPage.ZIndex = 21
CatsPage.Visible = false
CatsPage.Parent = Main

-- ================= HELPERS =================
local function card(parent, y, h)
    local c = Instance.new("Frame", parent)
    c.Size = UDim2.new(1, 0, 0, h or 40)
    c.Position = UDim2.new(0, 0, 0, y)
    c.BackgroundColor3 = Theme.Card
    c.ZIndex = 22
    Instance.new("UICorner", c).CornerRadius = UDim.new(0, 10)
    c.Parent = parent
    return c
end

local function mkButton(parent, text, y, color, w, x)
    local b = Instance.new("TextButton", parent)
    b.Size = UDim2.new(w or 1, -(w and 6 or 0), 0, 34)
    b.Position = UDim2.new(x or 0, x and 4 or 0, 0, y)
    b.BackgroundColor3 = color
    b.Text = text
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.ZIndex = 23
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.Parent = parent
    b.MouseEnter:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.12), { BackgroundColor3 = color + Color3.new(0.08, 0.08, 0.08) }):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.12), { BackgroundColor3 = color }):Play()
    end)
    return b
end

-- ================= MAIN PAGE =================
local statusCard = card(MainPage, 0, 62)
local statusIcon = Instance.new("TextLabel", statusCard)
statusIcon.Size = UDim2.new(0, 40, 0, 40)
statusIcon.Position = UDim2.new(0, 10, 0, 11)
statusIcon.BackgroundTransparency = 1
statusIcon.Text = "◇"
statusIcon.TextColor3 = Theme.Accent
statusIcon.Font = Enum.Font.GothamBold
statusIcon.TextSize = 22
statusIcon.ZIndex = 23
statusIcon.Parent = statusCard

local statusLbl = Instance.new("TextLabel", statusCard)
statusLbl.Size = UDim2.new(1, -60, 0, 22)
statusLbl.Position = UDim2.new(0, 50, 0, 12)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = "Ready  •  pilih kategori"
statusLbl.TextColor3 = Theme.Text
statusLbl.Font = Enum.Font.GothamBold
statusLbl.TextSize = 12
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.ZIndex = 23
statusLbl.Parent = statusCard

local categoryLbl = Instance.new("TextLabel", statusCard)
categoryLbl.Size = UDim2.new(1, -60, 0, 18)
categoryLbl.Position = UDim2.new(0, 50, 0, 34)
categoryLbl.BackgroundTransparency = 1
categoryLbl.Text = "Kategori: -"
categoryLbl.TextColor3 = Theme.Muted
categoryLbl.Font = Enum.Font.Gotham
categoryLbl.TextSize = 10
categoryLbl.TextXAlignment = Enum.TextXAlignment.Left
categoryLbl.ZIndex = 23
categoryLbl.Parent = statusCard

local barBg = Instance.new("Frame", MainPage)
barBg.Size = UDim2.new(1, 0, 0, 10)
barBg.Position = UDim2.new(0, 0, 0, 70)
barBg.BackgroundColor3 = Color3.fromRGB(28, 32, 48)
barBg.ZIndex = 22
Instance.new("UICorner", barBg).CornerRadius = UDim.new(0, 5)
barBg.Parent = MainPage

local barFill = Instance.new("Frame", barBg)
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = Theme.Green
barFill.ZIndex = 23
Instance.new("UICorner", barFill).CornerRadius = UDim.new(0, 5)
barFill.Parent = barBg

-- toggle row
local toggleCard = card(MainPage, 90, 44)
local toggleLbl = Instance.new("TextLabel", toggleCard)
toggleLbl.Size = UDim2.new(0.6, 0, 1, 0)
toggleLbl.Position = UDim2.new(0, 12, 0, 0)
toggleLbl.BackgroundTransparency = 1
toggleLbl.Text = "AUTO SUBMIT"
toggleLbl.TextColor3 = Theme.Text
toggleLbl.Font = Enum.Font.GothamBold
toggleLbl.TextSize = 11
toggleLbl.TextXAlignment = Enum.TextXAlignment.Left
toggleLbl.ZIndex = 23
toggleLbl.Parent = toggleCard

local toggleTrack = Instance.new("TextButton", toggleCard)
toggleTrack.Size = UDim2.new(0, 52, 0, 26)
toggleTrack.Position = UDim2.new(1, -64, 0, 9)
toggleTrack.BackgroundColor3 = Theme.Red
toggleTrack.Text = ""
toggleTrack.ZIndex = 23
Instance.new("UICorner", toggleTrack).CornerRadius = UDim.new(0, 13)
toggleTrack.Parent = toggleCard

local toggleKnob = Instance.new("Frame", toggleTrack)
toggleKnob.Size = UDim2.new(0, 20, 0, 20)
toggleKnob.Position = UDim2.new(0, 3, 0, 3)
toggleKnob.BackgroundColor3 = Color3.new(1, 1, 1)
toggleKnob.ZIndex = 24
Instance.new("UICorner", toggleKnob).CornerRadius = UDim.new(0, 10)
toggleKnob.Parent = toggleTrack

local btn1 = mkButton(MainPage, "DETECT", 144, Theme.Accent, 0.5)
local btn2 = mkButton(MainPage, "START", 144, Theme.Green, 0.5, 0.5)
local btn3 = mkButton(MainPage, "STOP", 186, Theme.Red, 0.5)
local btn4 = mkButton(MainPage, "DELAY 0.10", 186, Theme.Amber, 0.5, 0.5)
local btn5 = mkButton(MainPage, "COPY LOG", 228, Color3.fromRGB(60, 80, 120), 0.5)
local btn6 = mkButton(MainPage, "INFO", 228, Color3.fromRGB(80, 80, 100), 0.5, 0.5)

local toastLbl = Instance.new("TextLabel", MainPage)
toastLbl.Size = UDim2.new(1, 0, 0, 24)
toastLbl.Position = UDim2.new(0, 0, 0, 270)
toastLbl.BackgroundTransparency = 1
toastLbl.Text = ""
toastLbl.TextColor3 = Theme.Accent
toastLbl.Font = Enum.Font.GothamBold
toastLbl.TextSize = 10
toastLbl.ZIndex = 23
toastLbl.Parent = MainPage

local logLbl = Instance.new("TextLabel", MainPage)
logLbl.Size = UDim2.new(1, 0, 0, 150)
logLbl.Position = UDim2.new(0, 0, 0, 296)
logLbl.BackgroundColor3 = Theme.LogBg
logLbl.TextColor3 = Color3.fromRGB(150, 230, 170)
logLbl.Font = Enum.Font.Gotham
logLbl.TextSize = 9
logLbl.TextWrapped = true
logLbl.ZIndex = 22
Instance.new("UICorner", logLbl).CornerRadius = UDim.new(0, 8)
logLbl.Parent = MainPage

setLogSink(function(msg, all)
    if logLbl and logLbl.Parent then logLbl.Text = table.concat(all, "\n") end
    toastLbl.Text = msg
end)

setProgressSink(function(sent, total, cat)
    categoryLbl.Text = "Kategori: " .. tostring(cat or "-") .. " | " .. sent .. "/" .. total .. " terkirim"
    TweenService:Create(barFill, TweenInfo.new(0.12), {
        Size = UDim2.new(total > 0 and sent / total or 0, 0, 1, 0)
    }):Play()
end)

-- ================= CATEGORIES PAGE =================
local searchHint = Instance.new("TextLabel", CatsPage)
searchHint.Size = UDim2.new(1, 0, 0, 22)
searchHint.Position = UDim2.new(0, 0, 0, 0)
searchHint.BackgroundTransparency = 1
searchHint.Text = "PILIH KATEGORI  (" .. #KEYS .. ")"
searchHint.TextColor3 = Theme.Muted
searchHint.Font = Enum.Font.GothamBold
searchHint.TextSize = 11
searchHint.TextXAlignment = Enum.TextXAlignment.Left
searchHint.ZIndex = 22
searchHint.Parent = CatsPage

local Scroll = Instance.new("ScrollingFrame", CatsPage)
Scroll.Size = UDim2.new(1, 0, 0, 420)
Scroll.Position = UDim2.new(0, 0, 0, 26)
Scroll.BackgroundColor3 = Color3.fromRGB(18, 21, 32)
Scroll.BorderSizePixel = 0
Scroll.ScrollBarThickness = 5
Scroll.ZIndex = 22
Instance.new("UICorner", Scroll).CornerRadius = UDim.new(0, 8)
local layout = Instance.new("UIListLayout", Scroll)
layout.Padding = UDim.new(0, 4)
layout.SortOrder = Enum.SortOrder.LayoutOrder
local pad = Instance.new("UIPadding", Scroll)
pad.PaddingTop = UDim.new(0, 6)
pad.PaddingLeft = UDim.new(0, 6)
pad.PaddingRight = UDim.new(0, 6)
Scroll.Parent = CatsPage

local catBtns = {}
for i, k in ipairs(KEYS) do
    local b = Instance.new("TextButton", Scroll)
    b.Size = UDim2.new(1, -4, 0, 30)
    b.BackgroundColor3 = Theme.Card
    b.Text = k:gsub("_", " "):upper() .. "   " .. #DB[k]
    b.TextColor3 = Theme.Text
    b.Font = Enum.Font.Gotham
    b.TextSize = 10
    b.LayoutOrder = i
    b.ZIndex = 23
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    b.MouseButton1Click:Connect(function()
        setCat(k)
        statusLbl.Text = "Selected  •  " .. k
        categoryLbl.Text = "Kategori: " .. k .. " (" .. #DB[k] .. " jawaban)"
        for _, o in pairs(catBtns) do o.BackgroundColor3 = Theme.Card end
        b.BackgroundColor3 = Theme.Green
    end)
    catBtns[k] = b
    b.Parent = Scroll
end
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    Scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
end)

-- ================= EVENTS =================
local function updateToggle()
    local on = State.on
    TweenService:Create(toggleTrack, TweenInfo.new(0.15), { BackgroundColor3 = on and Theme.Green or Theme.Red }):Play()
    TweenService:Create(toggleKnob, TweenInfo.new(0.15), { Position = on and UDim2.new(1, -23, 0, 3) or UDim2.new(0, 3, 0, 3) }):Play()
    toggleLbl.Text = on and "AUTO SUBMIT  •  ON" or "AUTO SUBMIT"
end

toggleTrack.MouseButton1Click:Connect(function()
    State.on = not State.on
    updateToggle()
    log(State.on and "AUTO ON" or "AUTO OFF")
end)

btn1.MouseButton1Click:Connect(function()
    local k = detect()
    if k then
        setCat(k)
        statusLbl.Text = "Detected  •  " .. k
        categoryLbl.Text = "Kategori: " .. k .. " (" .. #DB[k] .. " jawaban)"
        log("DETECT => " .. k)
    else
        log("DETECT: kategori belum dikenal")
    end
end)

btn2.MouseButton1Click:Connect(function()
    State.on = true
    updateToggle()
    run()
end)

btn3.MouseButton1Click:Connect(function()
    State.on = false
    State.running = false
    updateToggle()
    log("STOP")
end)

btn4.MouseButton1Click:Connect(function()
    State.di = State.di % #DELAYS + 1
    State.delay = DELAYS[State.di]
    btn4.Text = "DELAY " .. string.format("%.2f", State.delay)
    log("Delay " .. string.format("%.2f", State.delay))
end)

btn5.MouseButton1Click:Connect(function()
    pcall(function() setclipboard(table.concat(getLog(), "\n")) end)
    log("log disalin")
end)

btn6.MouseButton1Click:Connect(function()
    local n = 0
    for _, v in pairs(DB) do n = n + #v end
    log("Kategori " .. #KEYS .. " | Jawaban " .. n .. " | Anti-dup " .. tostring(Config.SkipDuplicates))
end)

tabMain.MouseButton1Click:Connect(function()
    MainPage.Visible = true
    CatsPage.Visible = false
    tabMain.BackgroundColor3 = Theme.Accent
    tabCats.BackgroundColor3 = Theme.Card
    tabMain.TextColor3 = Color3.new(1, 1, 1)
    tabCats.TextColor3 = Theme.Muted
end)

tabCats.MouseButton1Click:Connect(function()
    MainPage.Visible = false
    CatsPage.Visible = true
    tabCats.BackgroundColor3 = Theme.Accent2
    tabMain.BackgroundColor3 = Theme.Card
    tabCats.TextColor3 = Color3.new(1, 1, 1)
    tabMain.TextColor3 = Theme.Muted
end)

minBtn.MouseButton1Click:Connect(function()
    if MainPage.Visible or CatsPage.Visible then
        MainPage.Visible = false
        CatsPage.Visible = false
        TabBar.Visible = false
        Main.Size = UDim2.new(0, 380, 0, 58)
        minBtn.Text = "+"
    else
        MainPage.Visible = true
        TabBar.Visible = true
        Main.Size = UDim2.new(0, 380, 0, 580)
        minBtn.Text = "-"
    end
end)

unBtn.MouseButton1Click:Connect(function()
    State.on = false
    State.running = false
    if Gui.Parent then Gui:Destroy() end
    if shadow.Parent then shadow:Destroy() end
end)

-- auto-start saat round terdeteksi
task.spawn(function()
    while Gui.Parent do
        task.wait(0.8)
        if Config.AutoStartOnRound and State.on and not State.running and not State.cat then
            local k = detect()
            if k then
                setCat(k)
                log("ROUND DETECTED => " .. k)
                run()
            end
        end
        if State.running and State.cat then
            categoryLbl.Text = "Kategori: " .. State.cat .. " | " .. State.sent .. "/" .. State.total .. " terkirim"
        end
    end
end)

updateToggle()
